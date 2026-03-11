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

namespace app\jobs\product;

use app\services\product\product\StoreProductServices;
use app\services\product\product\StoreCardRelatedServices;
use crmeb\basic\BaseJobs;
use crmeb\traits\QueueTrait;
use think\facade\Log;

class ProductRelatedJob extends BaseJobs
{
    use QueueTrait;

    public function doJob($id, $related)
    {
        try {
            /** @var StoreCardRelatedServices $cardRelatedServices */
            $cardRelatedServices = app()->make(StoreCardRelatedServices::class);
            $cardRelatedServices->handleCardRelated($id, $related);
        } catch (\Throwable $e) {
            Log::error('写入卡项关联商品发生错误,错误原因:' . $e->getMessage());
        }
        return true;
    }
}
