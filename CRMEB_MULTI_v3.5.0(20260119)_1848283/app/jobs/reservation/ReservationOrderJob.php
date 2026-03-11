<?php
// +----------------------------------------------------------------------
// | CRMEB [ CRMEB赋能开发者，助力企业发展 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2016~2026 https://www.crmeb.com All rights reserved.
// +----------------------------------------------------------------------
// | Licensed CRMEB并不是自由软件，未经许可不能去掉CRMEB相关版权
// +----------------------------------------------------------------------
// | Author: CRMEB Team <admin@crmeb.com>
// +----------------------------------------------------------------------

namespace app\jobs\reservation;


use app\services\order\StoreReservationOrderServices;
use crmeb\basic\BaseJobs;
use crmeb\traits\QueueTrait;

/**
 * 预约单消息队列
 * Class ReservationOrderJob
 * @package app\jobs
 */
class ReservationOrderJob extends BaseJobs
{
    use QueueTrait;

	/**
	 * 记录预约单核销，修改原订单状态
	 * @param $id
	 * @return bool
	 */
    public function saveReservationOrderWriteoff($id)
    {
		if (!$id) {
			return true;
		}
        try {
			/** @var StoreReservationOrderServices $reservationOrderService */
			$reservationOrderService = app()->make(StoreReservationOrderServices::class);
			$reservationOrderService->saveReservationOrderWriteoff((int)$id);
        } catch (\Throwable $e) {
//            Log::error('记录预约单核销，修改原订单状态,失败原因:' . $e->getMessage());
        }
        return true;
    }




}
