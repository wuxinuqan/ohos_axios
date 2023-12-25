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

axios.defaults.headers['authorization'] = 'customer-auto'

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
  baseUrl: string = DEMO_CONFIG.baseUrl;
  getUrl: string = DEMO_CONFIG.getUrl;
  postUrl: string = DEMO_CONFIG.postUrl;
  downloadUrl: string = DEMO_CONFIG.downloadUrl;
  uploadUrl: string = DEMO_CONFIG.uploadUrl;
  clientCert_noPassword: string = DEMO_CONFIG.clientCert_noPassword;
  clientCert_hasPassword: string = DEMO_CONFIG.clientCert_hasPassword;
  proxyUrl: string = DEMO_CONFIG.proxyUrl;
  psw:string = DEMO_CONFIG.psw;
  host: string =  DEMO_CONFIG.host;


  build() {
    Scroll(this.scroller) {
      Column() {
        Text('axios')
          .fontSize(28)
          .fontWeight(700)
          .fontColor('#000000')
          .margin({ top: 20, bottom: 25 })
        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
            Text(this.getUrl)
              .width('75%')
              .fontSize(14)
              .fontWeight(700)
              .fontColor('#000000')
              .borderStyle(BorderStyle.Solid)
              .borderWidth(1)
              .borderColor('#E6E7E8')
              .padding({ top: 5, bottom: 5, left: 10, right: 10 })
              .margin({ right: 10 })
            Button('get').width(120).onClick((e) => {
              this.get()
            })
          }
          .width('100%')
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 }).width('100%')

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
            Text(this.postUrl)
              .width('75%')
              .fontSize(14)
              .fontWeight(700)
              .fontColor('#000000')
              .borderStyle(BorderStyle.Solid)
              .borderWidth(1)
              .borderColor('#E6E7E8')
              .padding({ top: 5, bottom: 5, left: 10, right: 10 })
              .margin({ right: 10 })
            Button('post').width(120).onClick((e) => {
              this.post()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 10, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
            Text(this.getUrl)
              .width('75%')
              .fontSize(14)
              .fontWeight(700)
              .fontColor('#000000')
              .borderStyle(BorderStyle.Solid)
              .borderWidth(1)
              .borderColor('#E6E7E8')
              .padding({ top: 5, bottom: 5, left: 10, right: 10 })
              .margin({ right: 10 })
            Button('拦截器').width(120).onClick((e) => {
              this.interceptors()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
            Text(this.getUrl)
              .width('75%')
              .fontSize(14)
              .fontWeight(700)
              .fontColor('#000000')
              .borderStyle(BorderStyle.Solid)
              .borderWidth(1)
              .borderColor('#E6E7E8')
              .padding({ top: 5, bottom: 5, left: 10, right: 10 })
              .margin({ right: 10 })
            Button('默认设置').width(120).onClick((e) => {
              this.defaultSetting()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Column() {
              Text(this.downloadUrl)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
                .borderStyle(BorderStyle.Solid)
                .borderWidth(1)
                .borderColor('#E6E7E8')
                .padding({ top: 5, bottom: 5, left: 10, right: 10 })
                .margin({ right: 10 })
              Progress({ value: this.downloadProgress, type: ProgressType.Linear })
                .color('#009BE8').width('100%')
                .margin({ top: 8, right: 10 })
                .style({ strokeWidth: 10 })

            }.width('75%').borderStyle(BorderStyle.Solid)

            Button('下载').width(120).onClick((e) => {
              this.download()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Column() {
              Text(this.uploadUrl)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
                .borderStyle(BorderStyle.Solid)
                .borderWidth(1)
                .borderColor('#E6E7E8')
                .padding({ top: 5, bottom: 5, left: 10, right: 10 })
                .margin({ right: 10 })
              Progress({ value: this.uploadProgress, type: ProgressType.Linear })
                .color('#009BE8').width('100%')
                .margin({ top: 8, right: 10 })
                .style({ strokeWidth: 10 })
            }.width('75%').borderStyle(BorderStyle.Solid)

            Button('上传').width(120).onClick((e) => {
              this.upload()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Column() {
              Text(this.clientCert_noPassword)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
                .borderStyle(BorderStyle.Solid)
                .borderWidth(1)
                .borderColor('#E6E7E8')
                .padding({ top: 5, bottom: 5, left: 10, right: 10 })
                .margin({ right: 10 })
            }.width('75%').borderStyle(BorderStyle.Solid)

            Button('双向校验-无密码').width(120).onClick((e) => {
              this.settingClientCert()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Column() {
              Text(this.clientCert_hasPassword)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
                .borderStyle(BorderStyle.Solid)
                .borderWidth(1)
                .borderColor('#E6E7E8')
                .padding({ top: 5, bottom: 5, left: 10, right: 10 })
                .margin({ right: 10 })
            }.width('75%').borderStyle(BorderStyle.Solid)

            Button('双向校验_有密码').width(120).onClick((e) => {
              this.settingClientCert_password()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Column() {
              Text(this.uploadUrl)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
                .borderStyle(BorderStyle.Solid)
                .borderWidth(1)
                .borderColor('#E6E7E8')
                .padding({ top: 5, bottom: 5, left: 10, right: 10 })
                .margin({ right: 10 })
            }.width('75%').borderStyle(BorderStyle.Solid)

            Button('设置响应类型').width(120).onClick((e) => {
              this.settingResponseType()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Column() {
              Text(this.proxyUrl)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
                .borderStyle(BorderStyle.Solid)
                .borderWidth(1)
                .borderColor('#E6E7E8')
                .padding({ top: 5, bottom: 5, left: 10, right: 10 })
                .margin({ right: 10 })
            }.width('75%').borderStyle(BorderStyle.Solid)

            Button('设置代理').width(120).onClick((e) => {
              this.settingProxy()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

        Row() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
            Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Start, }) {
              Text("status: " + this.status)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
              Text("data: " + this.message)
                .width('100%')
                .fontSize(14)
                .fontWeight(700)
                .fontColor('#000000')
            }
            .width('75%')
            .padding(10)
            .height(200)
            .margin({ right: 10 })
            .borderStyle(BorderStyle.Solid)
            .borderWidth(1)
            .borderColor('#E6E7E8')

            Button('clear').width(120).onClick((e) => {
              this.clear()
            })
          }
        }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

      }
    }
    .scrollable(ScrollDirection.Vertical) // 滚动方向纵向
    .scrollBar(BarState.On) // 滚动条常驻显示
  }

  // get请求
  get() {
    this.clear()
    axios.get<string, AxiosResponse<string>, null>(this.getUrl).then((res: AxiosResponse) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // post请求
  post() {
    this.clear()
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

  // 拦截器
  interceptors() {
    this.clear()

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
    let formData = new FormData()
    // string
    // formData.append('name', 'admin')

    // uri
    formData.append('file', 'internal://cache/blue.jpg');

    axios.post<uploadModel, AxiosResponse<uploadModel>, FormData>(this.uploadUrl, formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      context: getContext(this),
      responseType: 'STRING',
      onUploadProgress: (progressEvent: AxiosProgressEvent): void => {
        console.info(JSON.stringify(progressEvent))
        this.uploadProgress = progressEvent && progressEvent.loaded && progressEvent.total ? Math.ceil(progressEvent.loaded / progressEvent.total * 100) : 0;
      },
    }).then((res: AxiosResponse<uploadModel>) => {
      this.status = res ? res.status : '';
      this.message = res ? JSON.stringify(res.data) : '';
      console.info('axios: ', JSON.stringify(res.headers));
    }).catch((err: AxiosError) => {
      this.status = '';
      this.message = err.message;
    })
  }

  // 设置双向证书校验(无密码）
  settingClientCert() {
    this.clear()

    let path_ca = ''; // 根证书路径
    let path_client = ''; // 客户端证书路径
    let path_key = ''; // 客户端密码路径

    // 获取根证书、客户端证书、客户端密码沙箱路径
    try {
      let context: Context = getContext(this);
      let ca: Uint8Array = context.resourceManager.getRawFileContentSync("oneWayAuth/ca.p12");
      let client: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_noPassword/p12/client.p12");
      let key: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_noPassword/p12/client.key");

      if (ca != null) {
        let filesDir: string = context.filesDir;
        path_ca = filesDir + "/ca.crt";
        let file = fs.openSync(path_ca, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, ca.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
      }
      if (client != null) {
        let filesDir: string = context.filesDir;
        path_client = filesDir + "/client.p12";
        let file = fs.openSync(path_client, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, client.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
      }
      if (key != null) {
        let filesDir: string = context.filesDir;
        path_key = filesDir + "/client.key";
        let file = fs.openSync(path_key, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, key.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
      }
    } catch (err) {
      console.info('run error: ', JSON.stringify(err));
    }

    axios<infoModel, AxiosResponse<infoModel>, null>({
      url: this.clientCert_noPassword,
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
  settingClientCert_password() {
    this.clear()

    let path_ca = ''; // 根证书路径
    let path_client = ''; // 客户端证书路径
    let path_key = ''; // 客户端密码路径

    // 获取根证书、客户端证书、客户端密码沙箱路径
    try {
      let context: Context = getContext(this);
      let ca: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_hasPassword/ca.crt");
      let client: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_hasPassword/pem/client.pem");
      let key: Uint8Array = context.resourceManager.getRawFileContentSync("mutualAuth_hasPassword/pem/client.key");

      if (ca != null) {
        let filesDir: string = context.filesDir;
        path_ca = filesDir + "/ca.crt";
        let file = fs.openSync(path_ca, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, ca.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
      }
      if (client != null) {
        let filesDir: string = context.filesDir;
        path_client = filesDir + "/client.pem";
        let file = fs.openSync(path_client, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, client.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
      }
      if (key != null) {
        let filesDir: string = context.filesDir;
        path_key = filesDir + "/client.key";
        let file = fs.openSync(path_key, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, key.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
      }
    } catch (err) {
      console.info('run error:', JSON.stringify(err));
    }

    axios<infoModel, AxiosResponse<infoModel>, null>({
      url: this.clientCert_hasPassword,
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

