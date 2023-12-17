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

import hilog from '@ohos.hilog';
import { describe, it, expect } from '@ohos/hypium'
import axios,{AxiosResponse} from '@ohos/axios';

export default function AxiosProxyTest() {
  describe('AxiosProxyTest.test', () => {
    const TAG = 'response time: '
    const DOMAIN = 0x0001

    it('proxy', 0, async (done: Function) => {
      let url = 'https://www.baidu.com/'
      let startTime = new Date().getTime()
        axios({
          url: url,
          method: 'get',
          proxy:{
            host: '1.94.37.200',
            port: 6443,
            exclusionList: []
          }
        }).then((res: AxiosResponse) => {
          let endTime = new Date().getTime()
          let averageTime = (endTime - startTime) * 1000
          hilog.info(DOMAIN, TAG, " proxy averageTime: " + averageTime + ' μs');
          expect(res.status === 200).assertTrue()
          done()
        })
    })

    it('proxy_http', 1, async (done: Function) => {
      let url = 'http://220.181.112.244/'
      let startTime = new Date().getTime()
      axios({
        url: url,
        method: 'get',
        proxy:{
          host: '1.94.37.200',
          port: 6443,
          exclusionList: []
        }
      }).then((res: AxiosResponse) => {
        let endTime = new Date().getTime()
        let averageTime = (endTime - startTime) * 1000
        hilog.info(DOMAIN, TAG, " proxy_http averageTime: " + averageTime + ' μs');
        expect(res.status === 200).assertTrue()
        done()
      })
    })
  })
}