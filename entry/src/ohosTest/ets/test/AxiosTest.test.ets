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
import { describe, beforeAll, it, expect } from '@ohos/hypium'
import axios, { AxiosError, AxiosHeaders } from '@ohos/axios';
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
import { LOG, XTS_CONFIG } from '../../../main/ets/common/Common'

export default function DiskLruCacheTest() {

  describe('AxiosTest', () => {
    const BASE_COUNT = 200
    const HTTP_COUNT = 2
    const BASELINE_REQUEST = 2500
    const TAG = LOG.TAG
    const DOMAIN = LOG.DOMAIN
    const config = XTS_CONFIG

    // get method
    it('get', 0, async (done: Function) => {
      let startTime = new Date().getTime()
      let configUrlTest: (index: number) => void = async (index) => {
        axios.get<normalResultModel, AxiosResponse<normalResultModel>, null>(config.getUrl).then((res: AxiosResponse<normalResultModel>) => {
          if (index < HTTP_COUNT) {
            configUrlTest(index + 1)
          } else {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " get method averageTime: " + averageTime + ' μs');
            expect(res.data.msg).assertEqual('查询成功')
            done()
          }
        })
      }
      configUrlTest(0)
    })

    // post method
    it('post', 1, async (done: Function) => {
      let startTime = new Date().getTime()
      let data: postDataModel = {
        pageNum: 1,
        pageSize: 4,
        newDate: 1
      }
      let configUrlTest: (index: number) => void = async (index) => {
        axios.post<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config.postUrl, data).then((res: AxiosResponse<normalResultModel>) => {
          if (index < HTTP_COUNT) {
            configUrlTest(index + 1)
          } else {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " post method averageTime: " + averageTime + ' μs');
            expect(res.data.msg).assertEqual('成功')
            done()
          }
        })
      }
      configUrlTest(0)
    })

    // download
    it('download_onDownloadProgress', 2, async (done: Function) => {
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
      axios<string, AxiosResponse<string>, null>({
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
        done()
      })
    })

    // upload
    it('upload_onUploadProgress', 3, async (done: Function) => {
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
      axios.post<uploadResultModel, AxiosResponse<uploadResultModel>, FormData>(config.uploadUrl, formData, {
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
        done()
      })
    })

    // upload_buffer
    it('upload_with_buffer', 4, async (done: Function) => {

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
        expect().assertFail()
        done()
      }
      let context: Context = GlobalContext.getContext().getObject("context") as Context
      let startTime = new Date().getTime()
      // 发送请求
      axios.post<uploadResultModel, AxiosResponse<uploadResultModel>, FormData>(config.uploadUrl, formData, {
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
        hilog.info(DOMAIN, TAG, " upload_with_buffer averageTime: " + averageTime + ' μs');
        expect(res.data.msg === 'success').assertTrue()
        done()
      }).catch((err:AxiosError)=>{
        hilog.info(DOMAIN, TAG, " upload_with_buffer error: " + JSON.stringify(err));
        expect().assertFail()
      })
    })

    // defaultSetting
    it('defaultSetting', 5, async (done: Function) => {
      axios.defaults.baseURL = config.defaultUrl
      axios.defaults.headers['customer-header'] = 'customer-value'
      axios.defaults.method = 'post'
      let data: postDataModel = {
        pageNum: 1,
        pageSize: 4,
        newDate: 1
      }
      let configUrlTest: (index: number) => void = async (index) => {
        axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>({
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
            done()
          }
        })
      }
      let startTime = new Date().getTime()
      configUrlTest(0)
    })

    // interceptors
    it('interceptors', 6, async (done: Function) => {
      let startTime = new Date().getTime()
      const myRequestInterceptor = axios.interceptors.request.use((config: InternalAxiosRequestConfig<null>) => {
        expect(config.baseURL === config.baseURL).assertTrue()
        return config;
      }, (error: AxiosError) => {
        return Promise.reject(error);
      })
      // response interceptors
      const myResponseInterceptor = axios.interceptors.response.use((response: AxiosResponse) => {
        response.data = 'hello world'
        return response;
      }, (error: AxiosError) => {
        return Promise.reject(error);
      })

      let configUrlTest: (index: number) => void = async (index) => {
        axios<string, AxiosResponse<string>, null>({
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
            done()
            axios.interceptors.request.eject(myRequestInterceptor);
            axios.interceptors.response.eject(myResponseInterceptor);
          }
        })
      }
      configUrlTest(0)
    })

    // create instance
    it('create_100', 7, async (done: Function) => {
      let startTime = new Date().getTime()
      for (let i = 0; i < BASE_COUNT; i++) {
        axios.create({})
      }
      let endTime = new Date().getTime()
      let averageTime = (endTime - startTime) * 1000/ BASE_COUNT
      hilog.info(DOMAIN, TAG, " create instance averageTime: " + averageTime + ' μs');
      expect(averageTime < BASELINE_REQUEST)
        .assertTrue()
      done()
    })

    // create instance
    it('formData', 8, async (done: Function) => {
      let formData = new Map([
        ['sign', 'tes']
      ])
      let startTime = new Date().getTime()
        axios.post(config.postUrl, formData,{
          url: config.getUrl,
          headers: { 'Content-Type': 'multipart/form-data' },
        }).then((res: AxiosResponse<string>) => {
            let endTime = new Date().getTime()
            let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
            hilog.info(DOMAIN, TAG, " interceptors averageTime: " + averageTime + ' μs');
            expect(res.status === 200)
              .assertTrue()
            done()
        })
    })


    it('header_number', 9, async (done: Function) => {
      let header= new AxiosHeaders()
      let uuid = 'FDHSAJKHFSAJHFDSKAL'
      let val = 'value'
      header.set('X-B3', uuid)
      header.set('hello', val)
      let headerObj = AxiosHeaders.from(header)
      expect(headerObj['X-B3']).assertEqual(uuid)
      expect(headerObj['hello']).assertEqual(val)
      done()
    })

    it('upload', 10, async (done: Function) => {
      let context: Context = GlobalContext.getContext().getObject("context") as Context;
      let cacheDir: string = context.cacheDir;

      let ca: Uint8Array = await context.resourceManager.getRawFileContent("oneWayAuth/ca.pem");


      let filePath = cacheDir + "/ca.pem";
      let file = fs.openSync(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      fs.writeSync(file.fd, ca.buffer);
      fs.fsyncSync(file.fd);
      fs.closeSync(file);


      let formData = new FormData()
      formData.append('file', 'internal://cache/ca.pem');
      let startTime = new Date().getTime()
      axios.post<uploadResultModel, AxiosResponse<uploadResultModel>, FormData>(config.uploadUrl, formData, {
        headers: {
          'Content-Type': 'multipart/form-data'
        },
        context: context,
      }).then((res: AxiosResponse<uploadResultModel>) => {
        let endTime = new Date().getTime()
        let averageTime = (endTime - startTime) * 1000/ HTTP_COUNT
        hilog.info(DOMAIN, TAG, " upload averageTime: " + averageTime + ' μs');
        expect(res.data.msg === 'success').assertTrue()
        done()
      })
    })

  })
}
