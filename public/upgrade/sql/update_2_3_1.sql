-- 新增配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
  (NULL, '0', 'pay_wechat_type', 'radio', '', '4', '0=>v2\r\n1=>v3', '1', '', '0', '0', '\"\"', '支付接口类型', '支付接口类型v2对应微信支付旧版v2支付。v3对应微信支付v3支付接口。支付证书可以通用一个。支付秘钥和v2旧版支付有区别。付款码支付请配置v2', '0', '1'),
  (NULL, '0', 'pay_weixin_serial_no', 'text', 'input', '4', '', '1', '', '100', '0', '\"\"', '证书序列号', '「商户API证书」的「证书序列号」，可以在证书管理里面查看', '0', '1'),
  (NULL, '0', 'v3_pay_weixin_key', 'text', 'input', '4', '', '1', '', '100', '0', '\"\"', 'v3支付KEY', '微信支付v3版本的支付密钥', '0', '1');

-- 店员表增加字段
ALTER TABLE `eb_system_store_staff` ADD COLUMN `is_store` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否是店员' AFTER `is_admin`;
UPDATE `eb_system_store_staff` set `is_store` = 1 where `is_admin` = 0 OR (`is_admin` = 1 AND `level` = 0);

-- 快递公司表 添加字段
ALTER TABLE `eb_express`
    ADD COLUMN `check_man` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否填写电子面单承载快递员名' AFTER `net`,
    ADD COLUMN `partner_name` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否填写电子面单客户账户名称' AFTER `check_man`,
    ADD COLUMN `is_code` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否填写电子面单承载编号' AFTER `partner_name`,
    ADD COLUMN `courier_name` varchar(100) NOT NULL DEFAULT '' COMMENT '承载快递员名' AFTER `net_name`,
    ADD COLUMN `customer_name` varchar(100) NOT NULL DEFAULT '' COMMENT '客户账户名称' AFTER `courier_name`,
    ADD COLUMN `code_name` varchar(100) NOT NULL DEFAULT '' COMMENT '电子面单承载编号' AFTER `customer_name`;

-- 企微媒体字段长度
ALTER TABLE `eb_work_media` CHANGE `media_id` `media_id` VARCHAR(500) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '媒体文件上传后获取的唯一标识';

-- 打开充值成功提醒发送和充值退款提醒发送短信通知
UPDATE eb_system_notification SET `is_sms` = 1,`sms_id` = 811355 WHERE `mark` = 'recharge_success';
UPDATE eb_system_notification SET `is_sms` = 1,`sms_id` = 811356 WHERE `mark` = 'recharge_order_refund_status';
UPDATE eb_system_notification SET `is_wechat` = 1 WHERE `mark` = 'price_revision';
UPDATE eb_system_notification SET `is_wechat` = 0 WHERE `mark` = 'kefu_send_extract_application';
UPDATE eb_system_notification SET `is_wechat` = 0 WHERE `mark` = 'send_admin_confirm_take_over';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM415939287' WHERE `mark` = 'order_postage_success';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM418528119' WHERE `mark` = 'order_takever';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM207284059' WHERE `mark` IN ('order_refund','recharge_order_refund_status','send_order_refund_no_status');
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM416122303' WHERE `mark` = 'order_deliver_success';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM409367318' WHERE `mark` IN ('order_user_groups_success','can_pink_success');
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM418350969' WHERE `mark` IN ('send_order_pink_fial','send_order_pink_clone');
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM418062102' WHERE `mark` = 'order_pay_success';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM418554923' WHERE `mark` = 'bargain_success';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM410867947' WHERE `mark` = 'open_pink_success';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM400590844' WHERE `mark` = 'order_brokerage';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM409880752' WHERE `mark` = 'bind_spread_uid';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM401202515' WHERE `mark` = 'price_revision';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM414089457' WHERE `mark` = 'recharge_success';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM405876306' WHERE `mark` = 'user_extract';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM403167119' WHERE `mark` = 'user_balance_change';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM408199008' WHERE `mark` = 'order_pay_false';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM201661503' WHERE `mark` = 'integral_accout';
UPDATE eb_system_notification SET `wechat_id` = 'OPENTM415269411' WHERE `mark` IN ('send_order_apply_refund','admin_pay_success_code');

UPDATE eb_template_message SET `tempkey` = 'OPENTM415939287',`notification_id` = '21', `name` = '订单发货通知',`content` = '{{first.DATA}}\r\n订单编号：{{keyword1.DATA}}\r\n发货日期：{{keyword2.DATA}}\r\n商品详细：{{keyword3.DATA}}\r\n物流公司：{{keyword4.DATA}}\r\n物流单号：{{keyword5.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM200565259';
UPDATE eb_template_message SET `tempkey` = 'OPENTM418528119',`notification_id` = '3', `name` = '订单收货通知',`content` = '{{first.DATA}}\r\n订单编号：{{keyword1.DATA}}\r\n商品名称：{{keyword2.DATA}}\r\n金额：{{keyword3.DATA}}\r\n时间：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM413386489';
UPDATE eb_template_message SET `tempkey` = 'OPENTM207284059',`notification_id` = '5,16,17', `name` = '退款通知',`content` = '{{first.DATA}}\r\n退款金额：{{keyword1.DATA}}\r\n退款时间：{{keyword2.DATA}}\r\n订单编号：{{keyword3.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM410119152';
UPDATE eb_template_message SET `tempkey` = 'OPENTM416122303',`notification_id` = '20', `name` = '订单配送通知',`content` = '{{first.DATA}}\r\n订单编号：{{keyword1.DATA}}\r\n订单金额：{{keyword2.DATA}}\r\n配送员：{{keyword3.DATA}}\r\n联系电话：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM207707249';
UPDATE eb_template_message SET `tempkey` = 'OPENTM409367318',`notification_id` = '11,23', `name` = '拼团成功通知',`content` = '{{first.DATA}}\r\n订单号：{{keyword1.DATA}}\r\n商品信息：{{keyword2.DATA}}\r\n拼团价格：{{keyword3.DATA}}\r\n组团信息：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM407456411';
UPDATE eb_template_message SET `tempkey` = 'OPENTM418350969',`notification_id` = '12,22', `name` = '拼团失败通知',`content` = '{{first.DATA}}\r\n订单号：{{keyword1.DATA}}\r\n商品信息：{{keyword2.DATA}}\r\n失败类型：{{keyword3.DATA}}\r\n失败原因：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM401113750';
UPDATE eb_template_message SET `tempkey` = 'OPENTM418062102',`notification_id` = '2', `name` = '订单支付成功通知',`content` = '{{first.DATA}}\r\n订单号：{{keyword1.DATA}}\r\n商品名称：{{keyword2.DATA}}\r\n支付金额：{{keyword3.DATA}}\r\n下单人：{{keyword4.DATA}}\r\n订单支付时间：{{keyword5.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM207791277';
UPDATE eb_template_message SET `tempkey` = 'OPENTM418554923',`notification_id` = '10', `name` = '砍价成功通知',`content` = '{{first.DATA}}\r\n商品名称：{{keyword1.DATA}}\r\n底价：{{keyword2.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM410292733';
UPDATE eb_template_message SET `tempkey` = 'OPENTM410867947',`notification_id` = '13', `name` = '开团成功提醒',`content` = '{{first.DATA}}\r\n商品信息：{{keyword1.DATA}}\r\n团长：{{keyword2.DATA}}\r\n拼团人数：{{keyword3.DATA}}\r\n截止时间：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM414349441';
UPDATE eb_template_message SET `tempkey` = 'OPENTM400590844',`notification_id` = '9', `name` = '佣金提醒',`content` = '{{first.DATA}}\r\n佣金金额：{{keyword1.DATA}}\r\n时间：{{keyword2.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM409909643';
UPDATE eb_template_message SET `tempkey` = 'OPENTM409880752',`notification_id` = '1', `name` = '绑定成功通知',`content` = '{{first.DATA}}\r\n姓名：{{keyword1.DATA}}\r\n绑定时间：{{keyword2.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM410239001';
UPDATE eb_template_message SET `tempkey` = 'OPENTM401202515',`notification_id` = '4', `name` = '订单修改价格通知',`content` = '{{first.DATA}}\r\n订单号：{{keyword1.DATA}}\r\n商品名称：{{keyword2.DATA}}\r\n下单时间：{{keyword3.DATA}}\r\n订单总价：{{keyword4.DATA}}\r\n订单状态：{{keyword5.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM410137124';
UPDATE eb_template_message SET `tempkey` = 'OPENTM414089457',`notification_id` = '7', `name` = '充值成功通知',`content` = '{{first.DATA}}\r\n充值时间：{{keyword1.DATA}}\r\n充值金额：{{keyword2.DATA}}\r\n充值状态：{{keyword3.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM411706852';
UPDATE eb_template_message SET `tempkey` = 'OPENTM405876306',`notification_id` = '14', `name` = '提现审核通知',`content` = '{{first.DATA}}\r\n提现金额：{{keyword1.DATA}}\r\n申请时间：{{keyword2.DATA}}\r\n审核状态：{{keyword3.DATA}}\r\n原因说明：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM418265600';
UPDATE eb_template_message SET `tempkey` = 'OPENTM403167119',`notification_id` = '15', `name` = '提现失败通知',`content` = '{{first.DATA}}\r\n提现金额：{{keyword1.DATA}}\r\n提现时间：{{keyword2.DATA}}\r\n原因说明：{{keyword3.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM408529050';
UPDATE eb_template_message SET `tempkey` = 'OPENTM408199008',`notification_id` = '26', `name` = '订单待支付提醒',`content` = '{{first.DATA}}\r\n订单金额：{{keyword1.DATA}}\r\n订单详情：{{keyword2.DATA}}\r\n订单编号：{{keyword3.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM413741318';
UPDATE eb_template_message SET `tempkey` = 'OPENTM201661503',`notification_id` = '8', `name` = '消费成功通知',`content` = '{{first.DATA}}\r\n商品名称：{{keyword1.DATA}}\r\n消费金额：{{keyword2.DATA}}\r\n抵扣积分：{{keyword3.DATA}}\r\n获得积分：{{keyword4.DATA}}\r\n消费时间：{{keyword5.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM418252271';
UPDATE eb_template_message SET `tempkey` = 'OPENTM415269411',`notification_id` = '18,19', `name` = '订单进度提醒',`content` = '{{first.DATA}}\r\n订单编号：{{keyword1.DATA}}\r\n订单内容：{{keyword2.DATA}}\r\n订单状态：{{keyword3.DATA}}\r\n时间：{{keyword4.DATA}}\r\n{{remark.DATA}}' WHERE `tempkey` = 'OPENTM408237350';

