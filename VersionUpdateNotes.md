# 版本更新注意事项
ohos_axios中部分代码直接引用了axios中源码，npm install安装之后ohos/axios与依赖的axios目录结构与源码的目录结构有差异，故每次发布npm新版本时，需更改部分文件引用路径。
- ohos_axios/index.js
```
import AxiosError from './node_modules/axios/lib/core/AxiosError';

// 修改为

import AxiosError from './../../axios/lib/core/AxiosError';
```

- ohos_axios/src/js/http.js
```
import buildURL from '../../node_modules/axios/lib/helpers/buildURL'
import buildFullPath from '../../node_modules/axios/lib/core/buildFullPath'
import settle from '../../node_modules/axios/lib/core/settle'
import AxiosError from '../../node_modules/axios/lib/core/AxiosError'

// 修改为

import buildURL from '../../../../axios/lib/helpers/buildURL';
import buildFullPath from '../../../../axios/lib/core/buildFullPath';
import settle from '../../../../axios/lib/core/settle';
import AxiosError from '../../../../axios/lib/core/AxiosError';
```

- ohos_axios/src/js/download.js
```
import buildURL from '../../node_modules/axios/lib/helpers/buildURL';
import buildFullPath from '../../node_modules/axios/lib/core/buildFullPath';
import settle from '../../node_modules/axios/lib/core/settle';
import AxiosError from '../../node_modules/axios/lib/core/AxiosError';

// 修改为
  
import buildURL from '../../../../axios/lib/helpers/buildURL';
import buildFullPath from '../../../../axios/lib/core/buildFullPath';
import settle from '../../../../axios/lib/core/settle';
import AxiosError from '../../../../axios/lib/core/AxiosError';

```
- ohos_axios/src/js/upload.js
```
import buildURL from '../../node_modules/axios/lib/helpers/buildURL';
import buildFullPath from '../../node_modules/axios/lib/core/buildFullPath';
import settle from '../../node_modules/axios/lib/core/settle';
import AxiosError from '../../node_modules/axios/lib/core/AxiosError';

// 修改为

import buildURL from '../../../../axios/lib/helpers/buildURL';
import buildFullPath from '../../../../axios/lib/core/buildFullPath';
import settle from '../../../../axios/lib/core/settle';
import AxiosError from '../../../../axios/lib/core/AxiosError';

```
- ohos_axios/src/js/transformRequest.js
```
import normalizeHeaderName from '../../node_modules/axios/lib/helpers/normalizeHeaderName';
import utils from '../../node_modules/axios/lib/utils';
import toFormData from '../../node_modules/axios/lib/helpers/toFormData';

// 修改为

import normalizeHeaderName from '../../../../axios/lib/helpers/normalizeHeaderName';
import utils from '../../../../axios/lib/utils';
import toFormData from '../../../../axios/lib/helpers/toFormData';

```
