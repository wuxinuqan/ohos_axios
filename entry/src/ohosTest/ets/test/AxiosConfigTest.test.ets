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
import { AxiosRequestConfig, Axios, AxiosResponse } from '@ohos/axios'
import { normalResultModel, postDataModel } from '../../../main/ets/types/types'

export default function AxiosConfigTest() {
  let config: AxiosRequestConfig;


  describe('AxiosConfigTest', () => {

    beforeAll(() => {
      // Presets an action, which is performed only once before all test cases of the test suite start.
      // This API supports only one parameter: preset action function.
      config = {
        url: '/knowledge/college/searchCollege',
        method: 'post',
        baseURL: 'https://www.openharmony.cn/backend',
        headers: {
          "Content-Type": "application/json"
        },
        data: {
          "newDate": 1,
          "pageNum": 1,
          "pageSize": 9
        },
        timeout: 1000,
      }
    })
    // config url
    it('url', 0, async () => {
      await axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config).then((res: AxiosResponse<normalResultModel>) => {
        expect(res.config.url === config.url)
          .assertTrue()
      })
    })

    // config data
    it('method', 1, async () => {
      await axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config).then((res: AxiosResponse<normalResultModel>) => {
        expect(res.config.method === config.method)
          .assertTrue()
      })
    })

    // config headers
    it('baseURL', 2, async () => {
      await axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config).then((res: AxiosResponse<normalResultModel>) => {
        expect(res.config.baseURL === config.baseURL)
          .assertTrue()
      })
    })

    // config headers
    it('headers', 3, async () => {
      await axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config).then((res: AxiosResponse<normalResultModel>) => {
        expect(res && res.config && res.config.headers && config && config.headers && (res.config.headers['Content-Type'] === config.headers['Content-Type']))
          .assertTrue()
      })
    })

    // config timeout
    it('timeout', 4, async () => {
      await axios<normalResultModel, AxiosResponse<normalResultModel>, postDataModel>(config).then((res: AxiosResponse<normalResultModel>) => {
        expect(res.config.timeout === config.timeout)
          .assertTrue()
      })
    })
  })
}
