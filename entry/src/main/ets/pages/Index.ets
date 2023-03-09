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
import axios from '@ohos/axios'
import { FormData } from '@ohos/axios'
import fs from '@ohos.file.fs';

axios.defaults.headers['authorization'] = 'customer-auto'
@Entry
@Component
struct Index {
  @State status: string | number = ''
  @State message: string = ''
  @State filename: string = 'blue.jpg'
  @State progress: string = ''
  @State downloadProgress: number = 0
  @State uploadProgress: number = 0
  @State baseUrl: string = 'http://10.100.195.234:3000'
  @State getUrl: string = 'http://10.100.195.234:3000/tpc/get'
  @State postUrl: string = 'http://10.100.195.234:3000/tpc/post'
  @State downloadUrl: string = 'http://10.100.195.234:3000/tpc/download/blue.jpg'
  @State uploadUrl: string = 'http://10.100.195.234:3000/tpc/upload'

  build() {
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
            .padding({top: 5, bottom: 5, left: 10, right: 10})
            .margin({ right: 10 })
          Button('get').width(120).onClick((e) => {
            this.get()
          })
        }
      }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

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
            .padding({top: 5, bottom: 5, left: 10, right: 10})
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
            .padding({top: 5, bottom: 5, left: 10, right: 10})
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
            .padding({top: 5, bottom: 5, left: 10, right: 10})
            .margin({ right: 10 })
          Button('默认设置').width(120).onClick((e) => {
            this.defaultSetting()
          })
        }
      }.padding({ left: 20, right: 20, bottom: 20, top: 0 })

      Row() {
        Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
          Column(){
            Text(this.downloadUrl)
              .width('100%')
              .fontSize(14)
              .fontWeight(700)
              .fontColor('#000000')
              .borderStyle(BorderStyle.Solid)
              .borderWidth(1)
              .borderColor('#E6E7E8')
              .padding({top: 5, bottom: 5, left: 10, right: 10})
              .margin({ right: 10 })
            Progress({ value: this.downloadProgress, type: ProgressType.Linear })
              .color('#009BE8').width('100%')
              .margin({ top: 8, right: 10 })
              .style({ strokeWidth: 10 })

          }.width('75%').borderStyle(BorderStyle.Solid)
          Button('下载').width(120).onClick((e)=>{
            this.download()
          })
        }
      }.padding({ left: 20, right: 20, bottom: 20, top: 0})

      Row() {
        Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start }) {
          Column(){
            Text(this.uploadUrl)
              .width('100%')
              .fontSize(14)
              .fontWeight(700)
              .fontColor('#000000')
              .borderStyle(BorderStyle.Solid)
              .borderWidth(1)
              .borderColor('#E6E7E8')
              .padding({top: 5, bottom: 5, left: 10, right: 10})
              .margin({ right: 10 })
            Progress({ value: this.uploadProgress, type: ProgressType.Linear })
              .color('#009BE8').width('100%')
              .margin({ top: 8, right: 10 })
              .style({ strokeWidth: 10 })
          }.width('75%').borderStyle(BorderStyle.Solid)
          Button('上传').width(120).onClick((e)=>{
            this.upload()
          })
        }
      }.padding({ left: 20, right: 20, bottom: 20, top: 0})

      Row() {
        Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Start}) {
          Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Start, }){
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
          }.width('75%').padding(10)
          .height(200)
          .margin({right: 10})
          .borderStyle(BorderStyle.Solid)
          .borderWidth(1)
          .borderColor('#E6E7E8')
          Button('clear').width(120).onClick((e)=>{
            this.clear()
          })
        }
      }.padding({ left: 20, right: 20, bottom: 20, top: 0})
    }
  }

  // get请求
  get(){
    this.clear()
    axios.get(this.getUrl).then(res=>{
      this.status = res.status
      this.message =  JSON.stringify(res.data);
    }).catch(err=>{
      this.message = err.message;
    })
  }

  // post请求
  post(){
    this.clear()
    axios({
      url: this.postUrl,
      method: 'post',
      data: {
        newDate: 1,
        pageNum : 1,
        pageSize: 4

      },
    }).then(res=>{
      this.status = res.status
      this.message = JSON.stringify(res.data);
    }).catch(err=>{
      this.status = ''
      this.message = err.message;
    })
  }

  // 拦截器
  interceptors(){
    this.clear()

    const myInterceptor = axios.interceptors.response.use(function (response) {
      // 对响应数据做点什么
      response.data = '在拦截器中，内容被更改了'
      return response;
    }, function (error) {
      // 对响应错误做点什么
      return Promise.reject(error);
    });

    axios({
      url: this.getUrl,
      method: 'get',
    }).then(res=>{
      this.status = res.status
      this.message =  JSON.stringify(res.data);
      // 移除拦截器
      axios.interceptors.response.eject(myInterceptor);
    }).catch(err=>{
      this.status = ''
      this.message =  err.message;
      // 移除拦截器
      axios.interceptors.response.eject(myInterceptor);
    })
  }

  // 默认设置
  defaultSetting(){
    this.clear()
    axios.defaults.baseURL = this.baseUrl
    axios.defaults.headers['customer-header'] = 'customer-value'
    axios.defaults.method = 'get'
    axios({
      url: this.getUrl,
    }).then(res=>{
      this.status = res.status
      this.message = JSON.stringify(res.data);
      axios.defaults.baseURL = ''
      axios.defaults.method = ''
      delete axios.defaults.headers['customer-header']
    }).catch(err=>{
      this.status = ''
      this.message = err.message;
      axios.defaults.baseURL = ''
      axios.defaults.method = ''
      delete axios.defaults.headers['customer-header']
    })
  }

  // 下载
  download(){
    this.clear()

    let filePath = (getContext(this) as any).cacheDir + '/0404.jpg'
    // 下载。如果文件已存在，则先删除文件。
    try {
      fs.accessSync(filePath);
      fs.unlinkSync(filePath);
    } catch(err) {}
    axios({
      url: this.downloadUrl,
      method: 'get',
      context: getContext(this),
      filePath: filePath,
      onDownloadProgress: (progressEvent:any):void=> {
        this.downloadProgress = Math.ceil( progressEvent.loaded/progressEvent.total * 100 )
      }
    }).then(res=>{
      this.status = res.status
      this.message =  JSON.stringify(res.data);
    }).catch(err=>{
      this.status = ''
      this.message =  err.message;
    })
  }

  // 上传
  upload() {
    this.clear()
    let formData = new FormData()
    // string
    // formData.append('name', 'admin')

    // uri
    formData.append('file', 'internal://cache/0404.jpg');

    axios.post(this.uploadUrl,formData ,{
      headers: { 'Content-Type': 'multipart/form-data' },
      context: getContext(this),
      onUploadProgress:(progressEvent: any ) :void=> {
        console.info(JSON.stringify(progressEvent))
        this.uploadProgress =  Math.ceil( progressEvent.loaded/progressEvent.total * 100 );
      },
    }).then(res=>{
      this.status = res.status
      this.message = JSON.stringify(res.data);
    }).catch(err=>{
      this.status = ''
      this.message =  err.message;
    })
  }

  clear(){
    this.uploadProgress = 0;
    this.downloadProgress = 0
    this.message = '';
    this.status = ''
  }
}

