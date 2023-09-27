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
import axios, { AxiosError } from '@ohos/axios';
import { FormData, AxiosResponse, AxiosProgressEvent, InternalAxiosRequestConfig } from '@ohos/axios'
import fs from '@ohos.file.fs';
import {
  ConfigModel,
  normalResultModel,
  postDataModel,
  downLoadResultModel,
  uploadResultModel
} from '../../../main/ets/types/types'
import { GlobalContext } from '../testability/GlobalContext';
import hilog from '@ohos.hilog';

export default function DiskLruCacheTest() {
  let config: ConfigModel;


  describe('AxiosTest', () => {
    const BASE_COUNT = 200
    const HTTP_COUNT = 2
    const BASELINE_REQUEST = 2500
    const TAG = 'response time: '
    const DOMAIN = 0x0001

    beforeAll(() => {
      // Presets an action, which is performed only once before all test cases of the test suite start.
      // This API supports only one parameter: preset action function.
      config = {
        defaultUrl: 'https://www.openharmony.cn/backend',
        path: '/knowledge/college/searchCollege',
        getUrl: 'https://www.openharmony.cn/backend/knowledge/secondaryPage/queryCarousel?type=5&category=1',
        postUrl: 'https://www.openharmony.cn/backend/knowledge/college/searchCollege',
        downloadUrl: 'http://images.openharmony.cn/330-%E8%BF%90%E8%90%A5%E5%9B%BE/Samples/icon1026/%E6%99%BA%E8%83%BD%E5%85%BB%E8%8A%B1%E6%9C%BA.png',
        uploadUrl: 'http://139.9.199.99:3000/tpc/upload',
      }
    })
    // get method
    it('get', 0, async () => {
      let startTime = new Date().getTime()
      let configUrlTest: (index: number) => void = async (index) => {
        await axios.get<normalResultModel, AxiosResponse<normalResultModel>, null>(config.getUrl).then((res: AxiosResponse<normalResultModel>) => {
          if (index < HTTP_COUNT) {
            configUrlTest(index + 1)
          } else {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " get method averageTime: " + averageTime + ' μs');
            expect(res.data.msg === '成功')
              .assertTrue()
          }
        })
      }
      configUrlTest(0)
    })

    // post method
    it('post', 1, async () => {
      let startTime = new Date().getTime()
      let data: postDataModel = {
        pageNum: 1,
        pageSize: 4,
        newDate: 1
      }
      let configUrlTest: (index: number) => void = async (index) => {
        await axios.post<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config.postUrl, data).then((res: AxiosResponse<normalResultModel>) => {
          if (index < HTTP_COUNT) {
            configUrlTest(index + 1)
          } else {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " post method averageTime: " + averageTime + ' μs');
            expect(res.data.msg === '成功')
              .assertTrue()
          }
        })
      }
      configUrlTest(0)
    })

    // download
    it('download_onDownloadProgress', 3, async () => {
      let cacheDir: string = GlobalContext.getContext().getObject("cacheDir") as string
      let filePath = cacheDir + '/334455.jpg'
      // 下载。如果文件已存在，则先删除文件。
      try {
        fs.accessSync(filePath);
        fs.unlinkSync(filePath);
      } catch (err) {
      }
      let context: Context = GlobalContext.getContext().getObject("context") as Context
      let startTime = new Date().getTime()
      await axios<string, AxiosResponse<string>, null>({
        url: config.downloadUrl,
        method: 'get',
        context: context,
        filePath: filePath,
        onDownloadProgress: (progressEvent: AxiosProgressEvent): void => {
          if (progressEvent.loaded == progressEvent.total) {
            expect(true).assertTrue()
          }
        }
      }).then((res: AxiosResponse<string>) => {
        let endTime = new Date().getTime()
        let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
        hilog.info(DOMAIN, TAG, " download_onDownloadProgress averageTime: " + averageTime + ' μs');
        expect(res.data === 'download success!')
          .assertTrue()
      })
    })

    // upload
    it('upload_onUploadProgress', 4, async () => {
      let cacheDir: string = GlobalContext.getContext().getObject("cacheDir") as string
      let filePath = cacheDir + "/6677.txt";
      let file = fs.openSync(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
      fs.writeSync(file.fd, 'hello world')
      fs.fsyncSync(file.fd);
      fs.closeSync(file);

      let formData = new FormData()
      formData.append('file', 'internal://cache/6677.txt');
      let context: Context = GlobalContext.getContext().getObject("context") as Context
      let startTime = new Date().getTime()
      await axios.post<uploadResultModel, AxiosResponse<uploadResultModel>, FormData>(config.uploadUrl, formData, {
        headers: {
          'Content-Type': 'multipart/form-data'
        },
        context: context,
        onUploadProgress: (progressEvent: AxiosProgressEvent): void => {
          if (progressEvent.loaded == progressEvent.total) {
            expect(true).assertTrue()
          }
        }
      }).then((res: AxiosResponse<uploadResultModel>) => {
        let endTime = new Date().getTime()
        let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
        hilog.info(DOMAIN, TAG, " upload_onUploadProgress averageTime: " + averageTime + ' μs');
        expect(res.data.msg === 'success').assertTrue()
      })
    })

    // upload_buffer
    it('upload_with_buffer', 6, async () => {

      let formData = new FormData()
      let cacheDir: string = GlobalContext.getContext().getObject("cacheDir") as string
      try {
        // 写入
        let path = cacheDir + '/test.txt';
        let file = fs.openSync(path, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE)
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
      } catch (err) {
        console.info('err:' + JSON.stringify(err));
      }
      let context: Context = GlobalContext.getContext().getObject("context") as Context
      let startTime = new Date().getTime()
      // 发送请求
      axios.post<uploadResultModel, AxiosResponse<uploadResultModel>, FormData>(config.uploadUrl, formData, {
        headers: {
          'Content-Type': 'multipart/form-data'
        },
        context: context,
      }).then((res: AxiosResponse<uploadResultModel>) => {
        let endTime = new Date().getTime()
        let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
        hilog.info(DOMAIN, TAG, " upload_with_buffer averageTime: " + averageTime + ' μs');
        expect(res.data.msg === 'upload success!').assertTrue()
      })
    })

    // defaultSetting
    it('defaultSetting', 2, async () => {
      axios.defaults.baseURL = config.defaultUrl
      axios.defaults.headers['customer-header'] = 'customer-value'
      axios.defaults.method = 'post'
      let data: postDataModel = {
        pageNum: 1,
        pageSize: 4,
        newDate: 1
      }
      let configUrlTest: (index: number) => void = async (index) => {
        await axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>({
          url: config.path,
          data: data
        }).then((res: AxiosResponse<normalResultModel>) => {
          if (index < HTTP_COUNT) {
            configUrlTest(index + 1)
          } else {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " defaultSetting averageTime: " + averageTime + ' μs');
            expect(res.data.msg === '成功')
              .assertTrue()
          }
        })
      }
      let startTime = new Date().getTime()
      configUrlTest(0)
    })


    // interceptors
    it('interceptors', 5, async () => {
      let startTime = new Date().getTime()
      axios.interceptors.request.use((config: InternalAxiosRequestConfig<null>) => {
        expect(config.baseURL === config.baseURL).assertTrue()
        return config;
      }, (error: AxiosError) => {
        return Promise.reject(error);
      })
      // response interceptors
      axios.interceptors.response.use((response: AxiosResponse) => {
        response.data = 'hello world'
        return response;
      }, (error: AxiosError) => {
        return Promise.reject(error);
      })

      let configUrlTest: (index: number) => void = async (index) => {
        await axios<string, AxiosResponse<string>, null>({
          method: 'get',
          url: config.getUrl,
        }).then((res: AxiosResponse<string>) => {
          if (index < HTTP_COUNT) {
            configUrlTest(index + 1)
          } else {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " interceptors averageTime: " + averageTime + ' μs');
            expect(res.data === 'hello world')
              .assertTrue()
          }
        })
      }
      configUrlTest(0)
    })


    // create instance
    it('create_100', 0, async () => {
      let startTime = new Date().getTime()
      for (let i = 0; i < BASE_COUNT; i++) {
        axios.create({})
      }
      let endTime = new Date().getTime()
      let averageTime = (endTime - startTime) * 1000/ BASE_COUNT
      hilog.info(DOMAIN, TAG, " create instance averageTime: " + averageTime + ' μs');
      expect(averageTime < BASELINE_REQUEST)
        .assertTrue()
    })
  })
}
