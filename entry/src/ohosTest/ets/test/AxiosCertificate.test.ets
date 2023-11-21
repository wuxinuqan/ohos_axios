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
import { describe, beforeAll, it, expect } from '@ohos/hypium'
import axios from '@ohos/axios';
import { AxiosRequestConfig, AxiosResponse, AxiosError } from '@ohos/axios'
import { infoModel, } from '../../../main/ets/types/types'
import fs from '@ohos.file.fs';
import { GlobalContext } from '../testability/GlobalContext';

export default function abilityTest() {

  describe('AxiosCertificate.test', () => {
    const TAG = 'response time: '
    const DOMAIN = 0x0001
    beforeAll(() => {
    })

    it('caPath', 0, async (done: Function) => {

      let context: Context = GlobalContext.getContext().getObject("context") as Context
      let value: Uint8Array = await context.resourceManager.getRawFileContent("ca.pem");
      if (!value) {
        expect().assertFail()
      } else {
        let filesDir: string = context.filesDir
        let filePath = filesDir + "/ca.pem";
        let file = fs.openSync(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, value.buffer);
        fs.fsyncSync(file.fd);
        fs.closeSync(file);
        let startTime = new Date().getTime()
        axios<infoModel, AxiosResponse<infoModel>, null>({
          url: 'https://1.94.37.200:8080/user/getUserByUuid?userUuid=1',
          method: 'get',
          caPath: filePath,
        }).then((res: AxiosResponse<infoModel>) => {
          let endTime = new Date().getTime()
          let averageTime = endTime - startTime
          hilog.info(DOMAIN, TAG, " caPath averageTime: " + averageTime + ' μs');
          hilog.info(DOMAIN, TAG, " caPath averageTime: " + JSON.stringify(res.status));
          expect(res && res.status && res.status === 200)
            .assertTrue()
          done()
        })
      }
    })
  })
}