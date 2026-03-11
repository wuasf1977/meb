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
 *预约单列表
 */
export function getReservationOrder(data) {
    return request({
        url: 'reservation/order/list',
        method: 'get',
		params: data
    });
}

/**
 *服务人员列表
 */
export function getAllStaffList() {
    return request({
        url: 'user/all_staff_list',
        method: 'get',
    });
}

/**
 *预约订单导出
 */
export function getExportOrder(data) {
    return request({
        url: 'export/reservation/order',
        method: 'get',
		params: data
    });
}

/**
 *预约单详情
 */
export function getOrderDetail(id) {
    return request({
        url: `reservation/order/detail/${id}`,
        method: 'get'
    });
}

/**
 *预约时间段
 */
export function getReservationTime(id) {
    return request({
        url: `reservation/order/product_time/${id}`,
        method: 'get',
    });
}

/**
 *预约单修改
 */
export function postOrderUpdate(id,data) {
    return request({
        url: `reservation/order/update/${id}`,
        method: 'post',
		data
    });
}

/**
 *预约单设置状态（开始、结束服务）
 */
export function postOrderService(id,data) {
    return request({
        url: `reservation/order/service/set/${id}`,
        method: 'post',
		data
    });
}

/**
 *预约单取消
 */
export function postOrderCancel(id) {
    return request({
        url: `reservation/order/cancel/${id}`,
        method: 'post'
    });
}

/**
 * 看板数据
 * @param {*} data 
 * @returns 
 */
export function reservationNoticeBoard(data) {
  return request({
      url: 'reservation/notice/board',
      method: 'get',
      params: data
  });
}

/**
 * 看板配置
 * @param {*} type 
 * @returns 
 */
export function noticeBoardConfig(type) {
  return request({
      url: `config/${type}`,
      method: 'get'
  });
}

/**
 * 看板配置保存
 * @param {*} type 
 * @param {*} data 
 * @returns 
 */
export function postNoticeBoardConfig(type, data) {
  return request({
      url: `config/${type}`,
      method: 'post',
      data
  });
}

/**
 * @description 获取省市区街道
 */
export function cityApi (data) {
    return request({
        url: 'city',
        method: 'get',
        params: data
    });
}