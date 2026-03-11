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


use app\jobs\system\SocketPushJob;
use app\services\product\product\StoreCardRelatedServices;
use app\services\product\product\StoreProductServices;
use app\services\product\sku\StoreProductAttrValueServices;
use crmeb\basic\BaseJobs;
use crmeb\traits\QueueTrait;

/**
 * 商品库存警戒提示
 * Class ProductStockTips
 * @package app\jobs\product
 */
class ProductStockTips extends BaseJobs
{
    use QueueTrait;


    public function doJob($productId, $send = 1)
    {
        /** @var StoreProductServices $make */
        $make = app()->make(StoreProductServices::class);
        $product = $make->get(['id' => $productId], ['stock', 'id', 'is_police', 'is_sold']);
        $store_stock = sys_config('store_stock') ?? 0;//库存预警界限
        /** @var StoreProductAttrValueServices $storeValueService */
        $storeValueService = app()->make(StoreProductAttrValueServices::class);
        /** @var StoreCardRelatedServices $relatedService */
        $relatedService = app()->make(StoreCardRelatedServices::class);
        $count = $storeValueService->getPolice([
            ['type', '=', 0],
            ['stock', '<=', $store_stock],
            ['product_id', '=', $productId]
        ]);
        $sold_count = $storeValueService->getPolice([
            ['type', '=', 0],
            ['product_type', '<>', 6],
            ['stock', '<=', 0],
            ['product_id', '=', $productId]
        ]);
        $product->is_sold = $sold_count ? 1 : 0;
        if($sold_count) {
            $relatedService->setStatus([$productId], 0);
        }
        if ($store_stock >= $product['stock'] || $count) {
            $product->is_police = 1;
            if ($send) {

				SocketPushJob::dispatch(['', 'STORE_STOCK', ['id' => $productId], 'admin']);
            }
        } else {
            $product->is_police = 0;
        }
        $product->save();
        return true;
    }

	/**
	 * 发送库存预警socket消息
	 * @param $productId
	 * @param $unique
	 * @param $type
	 * @return bool
	 */
	public function sendTips($productId, $unique, $type)
	{
		/** @var StoreProductAttrValueServices $make */
		$make = app()->make(StoreProductAttrValueServices::class);
		$stock = $make->value([
			'product_id' => $productId,
			'unique' => $unique,
			'type' => $type
		], 'stock');
		$store_stock = sys_config('store_stock') ?? 0;//库存预警界限
		if ($store_stock >= $stock) {
			SocketPushJob::dispatch(['', 'STORE_STOCK', ['id' => $productId], 'admin']);
		}
		return true;
	}

}
