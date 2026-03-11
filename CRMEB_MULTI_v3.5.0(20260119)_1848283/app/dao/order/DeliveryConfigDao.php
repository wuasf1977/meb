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

namespace app\dao\order;


use app\dao\BaseDao;
use app\model\order\DeliveryConfig;

/**
 * 门店同城配送配置
 * Class DeliveryConfigDao
 * @package app\dao\order
 */
class DeliveryConfigDao extends BaseDao
{

    /**
     * @return string
     */
    protected function setModel(): string
    {
        return DeliveryConfig::class;
    }

}
