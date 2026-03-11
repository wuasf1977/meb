<?php
// +----------------------------------------------------------------------
// | CRMEB [ CRMEB赋能开发者，助力企业发展 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2016~2023 https://www.crmeb.com All rights reserved.
// +----------------------------------------------------------------------
// | Licensed CRMEB并不是自由软件，未经许可不能去掉CRMEB相关版权
// +----------------------------------------------------------------------
// | Author: CRMEB Team <admin@crmeb.com>
// +----------------------------------------------------------------------

namespace crmeb\services\express\storage;

use AlibabaCloud\SDK\Dysmsapi\V20170525\Dysmsapi;
use AlibabaCloud\SDK\Dysmsapi\V20170525\Models\SendSmsRequest;
use AlibabaCloud\Tea\Exception\TeaError;
use AlibabaCloud\Tea\Utils\Utils\RuntimeOptions;
use crmeb\basic\BaseExpress;
use crmeb\basic\BaseSmss;
use crmeb\exceptions\ApiException;
use crmeb\services\HttpService;
use Darabonba\OpenApi\Models\Config as AliConfig;
use think\exception\ValidateException;
use think\facade\Config;
use think\facade\Log;


/**
 * Class Aliyun
 * @package crmeb\services\sms\storage
 */
class Aliyun extends BaseExpress
{

    protected string $appCode = '';

	protected string $api = 'https://wuliu.market.alicloudapi.com/kdi';

    /**
     * @param array $config
     * @return mixed|void
     */
    protected function initialize(array $config = [])
    {
        parent::initialize($config);
        $this->appCode = $config['app_code'] ?? '';
    }

	/**
	 * 查询快递
	 * @param string $num
	 * @param string $com
	 * @param string $type
	 * @return false|mixed
	 */
	public function query(string $num, string $com = '', string $type = '')
	{
		if (!$this->appCode) return false;
		$res = HttpService::getRequest($this->api, ['no' => $num, 'type' => $type], ['Authorization:APPCODE ' . $this->appCode]);
		return json_decode($res, true) ?: false;
	}

	/**
	 * 开通服务
	 * @return mixed
	 */
	public function open(){}


	/**
	 * 电子面单
	 * @return mixed
	 */
	public function dump($data) {}


	/**
	 * 面单模板
	 * @return mixed
	 */
	public function temp(string $com) {}

}
