/*
 * Copyright (c) 2022 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import axios from '@ohos/axios'
import { FormData } from '@ohos/axios'
import fileio from '@ohos.fileio';

@Entry
@Component
struct Index {
  @State message: string = ''
  @State filename: string = 'blue.jpg'
  @State progress: string = ''

  build() {
    Row() {
      Column() {
        if(this.progress) {
          Text(this.progress)
        }
        Text(this.message)
        Button('http').margin({ bottom: 20 }).onClick((e)=>{
          this.http()
        })
        Button('download').margin({ bottom: 20 }).onClick((e)=>{
          this.download()
        })
        Button('upload').margin({ bottom: 20 }).onClick((e)=>{
          this.upload()
        })
        Button('拦截器').margin({ bottom: 20 }).onClick((e)=>{
          this.interceptors()
        })
        Button('默认设置').margin({ bottom: 20 }).onClick((e)=>{
          this.defaultSetting()
        })
      }
      .width('100%')
    }
    .height('100%')
  }

  // 普通get/post/put/delete请求
  http(){
    this.clear()
    axios({
      url: 'http://10.100.195.234:3000/post',
      method: 'post',
      data: {titleId: 2, typeId: 1},
    }).then(res=>{
      this.message = JSON.stringify(res.data);
      console.info('result: ' + JSON.stringify(res.data));
    }).catch((err)=>{
      this.message = JSON.stringify(err);
    })
  }

  // 下载
  download(){
    this.clear()

    let filePath = (getContext(this) as any).cacheDir + '/blue.jpg'
    // 下载。如果文件已存在，则先删除文件。
    try {
      fileio.accessSync(filePath);
      fileio.unlinkSync(filePath);
    } catch(err) {}
    axios({
      url: 'http://10.100.195.234:3000/download/' + this.filename,
      method: 'get',
      context: getContext(this),
      filePath: filePath,
      headers:{
        'yep': '111'
      },
      onDownloadProgress: (progressEvent:any):void=> {
        this.progress = '下载进度：' + progressEvent.loaded + "/" +progressEvent.total + "===>" + Math.ceil( progressEvent.loaded/progressEvent.total * 100 ) + '%';
      }
    }).then((res)=>{
      this.message = '下载成功：' + JSON.stringify(res.data);
    }).catch((error)=>{
      this.message = '下载失败：' + JSON.stringify(error.message);
    })
  }

//上传
  upload() {
    this.clear()
    let formData = new FormData()
    // string
    // formData.append('name', 'admin')

    // uri
     formData.append('file', 'internal://cache/blue.jpg')

    // ArrayBuffer
//    ep

    axios.post('http://10.100.195.234:3000/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      context: getContext(this),
      onUploadProgress:(progressEvent: any ) :void=> {
        this.progress = '上传进度：' + progressEvent.loaded + "/" +progressEvent.total + "===>" + Math.ceil( progressEvent.loaded/progressEvent.total * 100 ) + '%';
      },
    }).then((res) => {
      this.message = "上传成功：" + JSON.stringify(res.data);
    }).catch(err => {
      this.message = '上传失败：' + JSON.stringify(JSON.stringify(err.message));
    })
  }

  // 拦截器
  interceptors(){
    this.clear()

    const myInterceptor = axios.interceptors.response.use(function (response) {
      // 对响应数据做点什么
      response.data.ClickCount += 100
      return response;
    }, function (error) {
      // 对响应错误做点什么
      return Promise.reject(error);
    });

    axios({
      url: 'http://10.100.195.234:3000/get',
      method: 'get',
    }).then(res=>{
      this.message = '拦截器：' + JSON.stringify(res.data);
      // 移除拦截器
      axios.interceptors.response.eject(myInterceptor);
    }).catch((err)=>{
      this.message = '拦截器错误：' + JSON.stringify(err);
      // 移除拦截器
      axios.interceptors.response.eject(myInterceptor);
    })
  }

  // 默认设置
  defaultSetting(){
    this.clear()
    axios.defaults.baseURL = 'http://10.100.195.234:3000'
    axios({
      url: '/get',
      method: 'get',
    }).then(res=>{
      this.message = '设置baseURL：' + JSON.stringify(res.data);
    }).catch((err)=>{
      this.message = '设置baseURL错误：' + JSON.stringify(err);
    })
  }

  clear(){
    this.progress = '';
    this.message = '';
  }
}

