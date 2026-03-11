// +----------------------------------------------------------------------
// | CRMEB [ CRMEB赋能开发者，助力企业发展 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2016~2026 https://www.crmeb.com All rights reserved.
// +----------------------------------------------------------------------
// | Licensed CRMEB并不是自由软件，未经许可不能去掉CRMEB相关版权
// +----------------------------------------------------------------------
// | Author: CRMEB Team <admin@crmeb.com>
// +----------------------------------------------------------------------
import request from '@/plugins/request';
/**
 *
 */
export function auth() {
    return request({
        url: 'auth',
        method: 'get'
    });
}

/**
 * 门店列表
 * @returns 
 */
export function storeListApi() {
    return request({
        url: 'system/store/list',
        method: 'get'
    });
}

export function getImportErrorDown(params) {
  return request({
      url: '/export/import/error/down',
      method: 'get',
      params
  });
}