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
import axios, {
  AxiosError,
  AxiosResponse,
  AxiosProgressEvent,
  InternalAxiosRequestConfig,
  AxiosRequestConfig
} from '@ohos/axios'
import { FormData } from '@ohos/axios'
import fs from '@ohos.file.fs';
import { idModel, infoModel, uploadModel } from '../types/types'
import { DEMO_CONFIG } from '../common/Common'
import { writeFile, readFile } from '../common/fileFs'

axios.defaults.headers['authorization'] = 'customer-auto'

const TAG = 'run error: '

@Entry
@Component
struct Index {
  scroller: Scroller = new Scroller()
  @State status: string | number = ''
  @State message: string = ''
  @State filename: string = 'blue.jpg'
  @State progress: string = ''
  @State downloadProgress: number = 0
  @State uploadProgress: number = 0
  @State showUrl: string = ''
  baseUrl: string = DEMO_CONFIG.baseUrl;
  getUrl: string = DEMO_CONFIG.getUrl;
  postUrl: string = DEMO_CONFIG.postUrl;
  putUrl: string = DEMO_CONFIG.putUrl;
  deleteUrl: string = DEMO_CONFIG.deleteUrl;
  downloadUrl: string = DEMO_CONFIG.downloadUrl;
  uploadUrl: string = DEMO_CONFIG.uploadUrl;
  clientCert_noPsw: string = DEMO_CONFIG.clientCert_noPsw;
  clientCert_hasPsw: string = DEMO_CONFIG.clientCert_hasPsw;
  proxyUrl: string = DEMO_CONFIG.proxyUrl;
  psw:string = DEMO_CONFIG.psw;
  host: string =  DEMO_CONFIG.host;


  build() {
    Scroll(this.scroller) {
      Column() {
        //axios标题
        Text('axios')
          .fontSize(28)
          .fontWeight(700)
          .fontColor('#000000')
          .margin({ top: 20, bottom: 25 })

        //请求按钮
        Flex({direction: FlexDirection.Row, alignItems: ItemAlign.Start ,wrap:FlexWrap.Wrap}){
          Button('Get')
            .width(100)
            .margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.get()
          })
          Button('GetCancel')
            .width(100)
            .margin({
              bottom: 10,
              right: 10
            }).onClick((e) => {
            this.getCancel()
          })
          Button('GetRequest')
            .width(100)
            .margin({
              bottom: 10,
              right: 10
            }).onClick((e) => {
            this.getRequest()
          })

          Button('axiosCreate')
            .width(100)
            .margin({
              bottom: 10,
              right: 10
            }).onClick((e) => {
            this.axiosCreate()
          })

          Button('Post').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.post()
          })
          Button('Put').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.put()
          })

          Button('Delete').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.delete()
          })

          Button('拦截器').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.interceptors()
          })

          Button('默认设置').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.defaultSetting()
          })

          Button('下载').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.download()
          })

          Button('上传').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.upload()
          })

          Button('双向校验(无密码)').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.settingClientCert()
          })

          Button('双向校验(有密码)').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.settingClientCert_psw()
          })

          Button('设置响应类型').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.settingResponseType()
          })

          Button('设置代理').width(100).margin({
            bottom: 10,
            right: 10
          }).onClick((e) => {
            this.settingProxy()
          })
        }

        //请求地址
        Column(){
          Text('请求地址')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({bottom: 10})
          Text(this.showUrl)
            .width('100%')
            .height(50)
            .fontSize(14)
            .fontWeight(700)
            .fontColor('#000000')
            .borderStyle(BorderStyle.Solid)
            .borderWidth(1)
            .borderColor('#E6E7E8')
        }
        .margin({top: 10, bottom: 20})
        .alignItems(HorizontalAlign.Start)

        //请求结果
        Column(){
          Text('请求结果')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({bottom: 10})
            .textAlign(TextAlign.Start)

          //进度条
          if (this.showUrl === this.uploadUrl){
            Text('上传进度')
            Progress({ value: this.uploadProgress, type: ProgressType.Linear })
              .color('#009BE8').width('100%')
              .margin({ top: 8, right: 10 })
              .style({ strokeWidth: 10 })
          }
          if (this.showUrl === this.downloadUrl){
            Text('下载进度')
            Progress({ value: this.downloadProgress, type: ProgressType.Linear })
              .color('#009BE8').width('100%')
              .margin({ top: 8, right: 10 })
              .style({ strokeWidth: 10 })
          }
          // 展示请求内容
          Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Start, }) {
            Text("Status: " + this.status)
              .width('100%')
              .fontSize(16)
              .fontWeight(700)
              .fontColor('#000000')
            Text("Data: " + this.message)
              .width('100%')
              .fontSize(16)
              .fontWeight(700)
              .fontColor('#000000')
              .maxLines(7)
          }
          .width('100%')
          .padding(10)
          .height(200)
          .margin({ right: 10 })
          .borderStyle(BorderStyle.Solid)
          .borderWidth(1)
          .borderColor('#E6E7E8')
        }
        .margin({top: 10, bottom: 20})
        .alignItems(HorizontalAlign.Start)
          Button('清空输入框内容').width(120).onClick((e) => {
            this.clear()
          })
      }
    }
    .scrollable(ScrollDirection.Vertical) // 滚动方向纵向
    .scrollBar(BarState.On) // 滚动条常驻显示
    .margin({left: 10, right: 10})
  }
  //getRequest请求
  getRequest() {
    this.clear()
    this.showUrl = this.getUrl

    axios.request<string, AxiosResponse<string>, null>({
      url: this.getUrl,
      method: 'get'
    }).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  //axiosCreate请求
  axiosCreate() {
    this.clear()
    this.showUrl = this.getUrl
    const instance = axios.create();

    instance.get<string, AxiosResponse<string>, null>(this.getUrl).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }
  // get请求
  get() {
    this.clear()
    this.showUrl = this.getUrl

    axios.get<string, AxiosResponse<string>, null>(this.getUrl).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }
  // getCancel请求
  getCancel() {
    const source = axios.CancelToken.source()
    this.clear()
    this.showUrl = this.getUrl

    axios.get<string, AxiosResponse<string>, null>(this.getUrl, {
      cancelToken: source.token
    }).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
    source.cancel()
  }

  // post请求
  post() {
    this.clear()
    this.showUrl = this.postUrl

    axios<infoModel, AxiosResponse<infoModel>, idModel>({
      url: this.postUrl,
      method: 'post',
      data: {
        id: 591
      },
    }).then((res: AxiosResponse<infoModel>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // delete请求
  delete() {
    this.clear()
    this.showUrl = this.deleteUrl

    axios.delete<string, AxiosResponse<string>, null>(this.deleteUrl).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // put请求
  put() {
    this.clear()
    this.showUrl = this.putUrl

    axios.put<string, AxiosResponse<string>, null>(this.putUrl).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 拦截器
  interceptors() {
    this.clear()
    this.showUrl = this.getUrl

    const myInterceptor = axios.interceptors.response.use((response: AxiosResponse) => {
      // 对响应数据做点什么
      response.data = '在拦截器中，内容被更改了'
      return response;
    }, (error: AxiosError) => {
      // 对响应错误做点什么
      return Promise.reject(error);
    });

    axios<infoModel[], AxiosResponse<infoModel[]>, null>({
      url: this.getUrl,
      method: 'get',
    }).then((res: AxiosResponse<infoModel[]>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
      // 移除拦截器
      axios.interceptors.response.eject(myInterceptor);
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
      // 移除拦截器
      axios.interceptors.response.eject(myInterceptor);
    })
  }

  // 默认设置
  defaultSetting() {
    this.clear()
    this.showUrl = this.getUrl

    axios.defaults.baseURL = this.baseUrl
    axios.defaults.headers['customer-header'] = 'customer-value'
    axios.defaults.method = 'get'
    axios<infoModel, AxiosResponse<infoModel>, null>({
      url: this.getUrl,
    }).then((res: AxiosResponse<infoModel>) => {
      this.status = res.status;
      this.message = JSON.stringify(res.data);
      axios.defaults.baseURL = '';
      axios.defaults.method = '';
      axios.defaults.headers['customer-header'] = null;
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
      axios.defaults.baseURL = '';
      axios.defaults.method = '';
      axios.defaults.headers['customer-header'] = null
    })
  }

  // 下载
  download() {
    this.clear()
    this.showUrl = this.downloadUrl

    let filePath = getContext(this).cacheDir + '/blue.jpg'
    // 下载。如果文件已存在，则先删除文件。
    try {
      fs.accessSync(filePath);
      fs.unlinkSync(filePath);
    } catch (err) {
    }
    axios<string, AxiosResponse<string>, null>({
      url: this.downloadUrl,
      method: 'get',
      context: getContext(this),
      filePath: filePath,
      onDownloadProgress: (progressEvent: AxiosProgressEvent): void => {
        this.downloadProgress = progressEvent && progressEvent.loaded && progressEvent.total ? Math.ceil(progressEvent.loaded / progressEvent.total * 100) : 0;
      }
    }).then((res: AxiosResponse<string>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 上传
  upload() {
    this.clear()
    this.showUrl = this.uploadUrl

    let context: Context = getContext(this);
    let ca: Uint8Array = context.resourceManager.getRawFileContentSync("oneWayAuth/ca.pem");
    let cacheDir: string = context.cacheDir;
    let buffer:ArrayBuffer = new ArrayBuffer(1024);
    try {
      writeFile(cacheDir, 'ca.pem', ca.buffer);
      // 读取
      buffer = readFile(cacheDir + '/ca.pem');
    }catch (err){
      console.error(TAG, JSON.stringify(err))
    }

    let formData = new FormData();
    formData.append('file', buffer);
    formData.append('name', 'yyywp');

    axios.post<uploadModel, AxiosResponse<uploadModel>, FormData>(this.uploadUrl, formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      context: getContext(this),
      onUploadProgress: (progressEvent: AxiosProgressEvent): void => {
        console.info(TAG, JSON.stringify(progressEvent))
        this.uploadProgress = progressEvent && progressEvent.loaded && progressEvent.total ? Math.ceil(progressEvent.loaded / progressEvent.total * 100) : 0;
      },
    }).then((res: AxiosResponse<uploadModel>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
      console.info(TAG, JSON.stringify(res.headers));
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 设置双向证书校验(无密码）
  settingClientCert() {
    this.clear()
    this.showUrl = this.clientCert_noPsw

    let path_ca = ''; // 根证书路径
    let path_client = ''; // 客户端证书路径
    let path_key = ''; // 客户端密码路径

    // 获取根证书、客户端证书、客户端密码沙箱路径
    try {
      let context: Context = getContext(this);
      let ca: Uint8Array = context.resourceManager.getRawFileContentSync("oneWayAuth/ca.p12");
      let client: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_noPsw/p12/client.p12");
      let key: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_noPsw/p12/client.key");
      let cacheDir: string = context.cacheDir;

      if (ca != null) {
        path_ca = cacheDir + "/ca.crt";
        writeFile(cacheDir, 'ca.crt', ca.buffer)
      }
      if (client != null) {
        path_client = cacheDir + "/client.p12";
        writeFile(cacheDir, 'client.p12', client.buffer)
      }
      if (key != null) {
        path_key = cacheDir + "/client.key";
        writeFile(cacheDir, 'client.key', key.buffer)
      }
    } catch (err) {
      console.info(TAG, JSON.stringify(err));
    }

    axios<infoModel, AxiosResponse<infoModel>, null>({
      url: this.clientCert_noPsw,
      method: 'get',
      caPath: path_ca,
      clientCert: {
        certPath: path_client,
        certType: 'p12',
        keyPath: path_key,
      }
    }).then((res: AxiosResponse<infoModel>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 设置双向证书校验(有密码）
  settingClientCert_psw() {
    this.clear()
    this.showUrl = this.clientCert_hasPsw

    let path_ca = ''; // 根证书路径
    let path_client = ''; // 客户端证书路径
    let path_key = ''; // 客户端密码路径

    // 获取根证书、客户端证书、客户端密码沙箱路径
    try {
      let context: Context = getContext(this);
      let ca: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_hasPsw/ca.crt");
      let client: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_hasPsw/pem/client.pem");
      let key: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_hasPsw/pem/client.key");
      let cacheDir: string = context.cacheDir;

      if (ca != null) {
        path_ca = cacheDir + "/ca.crt";
        writeFile(cacheDir, 'ca.crt', ca.buffer)
      }
      if (client != null) {
        path_client = cacheDir + "/client.pem";
        writeFile(cacheDir, 'client.pem', client.buffer)
      }
      if (key != null) {
        path_key = cacheDir + "/client.key";
        writeFile(cacheDir, 'client.key', key.buffer)
      }
    } catch (err) {
      console.info(TAG, JSON.stringify(err));
    }

    axios<infoModel, AxiosResponse<infoModel>, null>({
      url: this.clientCert_hasPsw,
      method: 'get',
      caPath: path_ca,
      clientCert: {
        certPath: path_client,
        certType: 'pem',
        keyPath: path_key,
        keyPasswd: this.psw
      }
    }).then((res: AxiosResponse<infoModel>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 设置响应类型
  settingResponseType() {
    this.clear()
    this.showUrl = this.getUrl

    axios<string, AxiosResponse<string>, null>({
      url: this.getUrl,
      method: 'get',
      responseType: 'array_buffer'
    }).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      if (res.data instanceof ArrayBuffer) {
        this.message = res ? 'responseType设置成功' : '';
      }
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 设置代理
  settingProxy() {
    this.clear()
    this.showUrl = this.proxyUrl

    axios<string, AxiosResponse<string>, null>({
      url: this.proxyUrl,
      method: 'get',
      proxy: {
        host: this.host,
        port: 6443,
        exclusionList: []
      }
    }).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  clear() {
    this.uploadProgress = 0;
    this.downloadProgress = 0
    this.message = '';
    this.status = '';
  }
}

