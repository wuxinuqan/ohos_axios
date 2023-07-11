/*
 * The MIT License (MIT)
 * Copyright (C) 2023 Huawei Device Co., Ltd.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 */
import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium'
import axios from '@ohos/axios';
import { FormData } from '@ohos/axios'
import fs from '@ohos.file.fs';


export default function DiskLruCacheTest() {
  let config;


  describe('AxiosTest', function () {

    beforeAll(() => {
      // Presets an action, which is performed only once before all test cases of the test suite start.
      // This API supports only one parameter: preset action function.
      config = {
        defaultUrl: 'https://www.openharmony.cn/backend',
        path: '/knowledge/college/searchCollege',
        getUrl: 'https://growing.openharmony.cn/backend/knowledge/learningPractices/pageList?id=53&pageSize=9&pageNum=1',
        postUrl: 'https://www.openharmony.cn/backend/knowledge/college/searchCollege',
        downloadUrl: 'http://images.openharmony.cn/330-%E8%BF%90%E8%90%A5%E5%9B%BE/Samples/icon1026/%E6%99%BA%E8%83%BD%E5%85%BB%E8%8A%B1%E6%9C%BA.png',
        uploadUrl: 'http://81.71.17.188:8082/uploadFile',
      }
    })
    // get method
    it('get', 0, async () => {
      await axios({
        method: 'get',
        url: config.getUrl,
      }).then((res) => {
        expect(res.data.msg === '成功')
          .assertTrue()
      })
    })

    // post method
    it('post', 1, async () => {
      await axios({
        method: 'post',
        url: config.postUrl,
        data: {
          "pageNum": 1,
          "pageSize": 4,
          "newDate": 1
        }
      }).then((res) => {
        expect(res.data.msg === '成功')
          .assertTrue()
      })
    })

    // download
    it('download_onDownloadProgress', 3, async () => {
      let filePath = globalThis.cacheDir + '/334455.jpg'
      // 下载。如果文件已存在，则先删除文件。
      try {
        fs.accessSync(filePath);
        fs.unlinkSync(filePath);
      } catch (err) {
      }
      await axios({
        url: config.downloadUrl,
        method: 'get',
        context: globalThis.context,
        filePath: filePath,
        onDownloadProgress: (progressEvent: any): void => {
          if (progressEvent.loaded == progressEvent.total) {
            expect(true).assertTrue()
          }
        }
      }).then((res) => {
        expect(res.data === 'download success!')
          .assertTrue()
      })
    })

    // upload
    it('upload_onUploadProgress', 4, async () => {

      let filePath = globalThis.cacheDir + "/6677.txt";
      let file = fs.openSync(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
      fs.writeSync(file.fd, 'hello world')
      fs.fsyncSync(file.fd);
      fs.closeSync(file);

      let formData = new FormData()
      formData.append('file', 'internal://cache/6677.txt');

      await axios.post( config.uploadUrl, formData, {
        headers: {
          'Content-Type': 'multipart/form-data'
        },
        context: globalThis.context,
        onUploadProgress: (progressEvent: any): void => {
          if (progressEvent.loaded == progressEvent.total) {
            expect(true).assertTrue()
          }
        }
      }).then((res) => {
        expect(res.data === 'upload success!').assertTrue()
      })
    })

    // upload_buffer
    it('upload_with_buffer', 6, async () => {

      var formData = new FormData()
      let cacheDir = globalThis.cacheDir
      try {
        // 写入
        let path = cacheDir + '/test.txt';
        let file =  fs.openSync(path , fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE)
        fs.writeSync(file.fd, "hello, world");
        fs.fsyncSync(file.fd);
        fs.closeSync(file.fd);

        // 读取
        let file2 = fs.openSync(path, 0o2);
        let stat = fs.lstatSync(path);
        let buf2 = new ArrayBuffer(stat.size);
        fs.readSync(file2.fd, buf2);
        fs.fsyncSync(file2.fd);
        fs.closeSync(file2.fd);

        formData.append('file', buf2, 'test.txt');
      }catch(err){
        console.info('err:' + JSON.stringify(err));
      }
      // 发送请求
      axios.post(config.uploadUrl, formData, {
        headers: { 'Content-Type': 'multipart/form-data' },
        context: globalThis.context,
      }).then((res) => {
        expect(res.data === 'upload success!').assertTrue()
      })
    })

    // defaultSetting
    it('defaultSetting', 2, async () => {
      axios.defaults.baseURL = config.defaultUrl
      axios.defaults.headers['customer-header'] = 'customer-value'
      axios.defaults.method = 'post'
      await axios({
        url: config.path,
        data: {
          "pageNum": 1,
          "pageSize": 4,
          "newDate": 1
        }
      }).then((res) => {
        expect(res.data.msg === '成功').assertTrue()
      })
    })

    // interceptors
    it('interceptors', 5, async () => {
      axios.interceptors.request.use(function (config) {
        expect(config.baseURL === config.baseURL).assertTrue()
        return config;
      }, function (error) {
        return Promise.reject(error);
      })
      // response interceptors
      axios.interceptors.response.use(function (response) {
        response.data = 'hello world'
        return response;
      }, function (error) {
        return Promise.reject(error);
      })
      await axios({
        method: 'get',
        url: config.getUrl,
      }).then((res) => {
        expect(res.data === 'hello world').assertTrue()
      })
    })

  })
}
