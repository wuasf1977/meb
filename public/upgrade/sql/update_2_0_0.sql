-- 商品增加配送方式
ALTER TABLE `eb_store_product`  ADD `delivery_type` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '商品配送方式（1、快递，2、到店核销，3、门店配送）'  AFTER `postage`;

-- 增加菜单类型
ALTER TABLE `eb_system_menus`  ADD `type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '菜单类型1:平台2:门店'  AFTER `pid`;

-- 角色增加类型
ALTER TABLE `eb_system_role`  ADD `type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '角色类型1:平台2:门店'  AFTER `id`;
-- 增加门店id
ALTER TABLE `eb_system_role`  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID'  AFTER `type`;

-- 门店店员账号密码
ALTER TABLE `eb_system_store_staff`  ADD `account` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '账号'  AFTER `uid`,
    ADD `pwd` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '密码'  AFTER `account`,
    ADD `roles` VARCHAR(255) NULL DEFAULT '' COMMENT '管理权限'  AFTER `phone`,
    ADD `last_ip` VARCHAR(16) NOT NULL DEFAULT '' COMMENT '最后一次登录ip'  AFTER `roles`,
    ADD `last_time` INT(10) NOT NULL DEFAULT '0' COMMENT '最后一次登录时间'  AFTER `last_ip`,
    ADD `login_count` INT(10) NOT NULL DEFAULT '0' COMMENT '登录次数'  AFTER `last_time`,
    ADD `level` TINYINT(3) NOT NULL DEFAULT '1' COMMENT '级别'  AFTER `login_count`,
    ADD `is_admin` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否是管理员' AFTER `verify_status`,
    ADD `is_manager` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否是店长' AFTER `is_admin`,
    ADD `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除'  AFTER `status`;

-- 移动门店id顺序
ALTER TABLE `eb_system_store_staff` CHANGE `store_id` `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店id' AFTER `id`;
ALTER TABLE `eb_system_store_staff` ADD `order_status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '订单管理' AFTER `verify_status`;

-- 订单商品表增加主键
ALTER TABLE `eb_store_order_cart_info`  ADD `id` INT(10) NOT NULL AUTO_INCREMENT  FIRST,  ADD   PRIMARY KEY  (`id`);
ALTER TABLE `eb_store_order_cart_info`  ADD `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID'  AFTER `cart_id`;
ALTER TABLE `eb_store_order_cart_info`  ADD `delivery_id` INT(10) NOT NULL DEFAULT '0' COMMENT '配送员ID'  AFTER `staff_id`;
ALTER TABLE `eb_store_order_cart_info`  ADD `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '添加时间' AFTER `unique`;
ALTER TABLE `eb_store_order_cart_info`  ADD `is_writeoff` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否核销'  AFTER `split_status`;
ALTER TABLE `eb_store_order_cart_info`  ADD `writeoff_time` int(10) NOT NULL DEFAULT '0' COMMENT '核销时间'  AFTER `is_writeoff`;

-- 附件分类
ALTER TABLE `eb_system_attachment_category`  ADD `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店'  AFTER `pid`,  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `type`;

-- 附件
ALTER TABLE `eb_system_attachment`  ADD `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店'  AFTER `att_id`,  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `type`;

-- 配送员
ALTER TABLE `eb_delivery_service`  ADD `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店'  AFTER `uid`,  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `type`, ADD `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除'  AFTER `status`;

-- 修改标签字段
ALTER TABLE `eb_category` CHANGE `type` `group` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '分类类型0=标签分类，1=快捷短语分类';
ALTER TABLE `eb_category`  ADD `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店'  AFTER `pid`,  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `type`;

-- 门店用户标签
ALTER TABLE `eb_user_label` ADD `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店' AFTER `id`;
ALTER TABLE `eb_user_label` ADD `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店ID' AFTER `type`;

-- 门店评论
ALTER TABLE `eb_store_product_reply` ADD `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店id' AFTER `oid`, ADD `type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '类型：1平台2:门店' AFTER `oid`;


-- 用户标签关联表
ALTER TABLE `eb_user_label_relation`  ADD `id` INT(10) NOT NULL AUTO_INCREMENT  FIRST,  ADD   PRIMARY KEY  (`id`);
ALTER TABLE `eb_user_label_relation`  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID'  AFTER `uid`;

-- 用户充值
ALTER TABLE `eb_user_recharge`  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `id`;
ALTER TABLE `eb_user_recharge`  ADD `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID'  AFTER `uid`;

-- 用户推广
ALTER TABLE `eb_user_spread`  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `id`;
ALTER TABLE `eb_user_spread`  ADD `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID'  AFTER `uid`;


ALTER TABLE `eb_system_store` ADD `is_store` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否到店核销' AFTER `is_del`;

ALTER TABLE `eb_system_store` ADD `valid_range` INT(10) NOT NULL DEFAULT '0' COMMENT '有效距离' AFTER `valid_time`;
-- 门店增加财务相关字段
ALTER TABLE `eb_system_store` ADD `bank_code` varchar(32) NOT NULL DEFAULT '0' COMMENT '银行卡' AFTER `longitude`, ADD `bank_address` varchar(256) NOT NULL DEFAULT '' COMMENT '开户地址' AFTER `bank_code`, ADD `alipay_account` varchar(64) NOT NULL DEFAULT '' COMMENT '支付宝账号' AFTER `bank_address`,
ADD `alipay_qrcode_url` varchar(255) NOT NULL DEFAULT '' COMMENT '支付宝二维码地址' AFTER `alipay_account`, ADD `wechat` varchar(15) NOT NULL DEFAULT '' COMMENT '微信号' AFTER `alipay_qrcode_url`,ADD `wechat_qrcode_url` varchar(255) NOT NULL DEFAULT '' COMMENT '二维码地址' AFTER `wechat`;

ALTER TABLE `eb_system_store` ADD `province` INT(10) NOT NULL DEFAULT '0' COMMENT '省ID' AFTER `address`,
ADD `city` INT(10) NOT NULL DEFAULT '0' COMMENT '市ID' AFTER `province`,
ADD `area` INT(10) NOT NULL DEFAULT '0' COMMENT '区ID' AFTER `city`,
ADD `street` INT(10) NULL DEFAULT '0' COMMENT '街道ID' AFTER `area`;

ALTER TABLE `eb_system_store`  ADD `day_start` VARCHAR(20) NULL DEFAULT '' COMMENT '每日营业开始时间'  AFTER `day_time`,  ADD `day_end` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '每日营业结束时间'  AFTER `day_start`;

-- 门店提现表
CREATE TABLE IF NOT EXISTS `eb_store_extract` (
    `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
    `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '门店ID',
    `store_staff_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '门店店员ID',
    `extract_type` varchar(32) NOT NULL DEFAULT 'bank' COMMENT 'bank = 银行卡 alipay = 支付宝wx=微信',
    `bank_code` varchar(32) NOT NULL DEFAULT '0' COMMENT '银行卡',
    `bank_address` varchar(256) NOT NULL DEFAULT '' COMMENT '开户地址',
    `alipay_account` varchar(64) NOT NULL DEFAULT '' COMMENT '支付宝账号',
    `wechat` varchar(15) NOT NULL DEFAULT '' COMMENT '微信号',
    `qrcode_url` varchar(255) NOT NULL DEFAULT '' COMMENT '二维码地址',
    `extract_price` decimal(8,2) unsigned NOT NULL DEFAULT '0.00' COMMENT '提现金额',
    `mark` varchar(512) NOT NULL DEFAULT '',
    `balance` decimal(8,2) unsigned NOT NULL DEFAULT '0.00',
    `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '-1 未通过 0 审核中 1 已提现',
    `pay_status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0 未转账 1 已转账',
    `store_mark` varchar (255) NOT NULL DEFAULT '' COMMENT '门店备注',
    `admin_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '管理员ID',
    `fail_msg` varchar(128) NOT NULL DEFAULT '' COMMENT '无效原因',
    `fail_time` int(10) unsigned NOT NULL DEFAULT '0',
    `add_time` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '添加时间',
PRIMARY KEY (`id`) USING BTREE,
KEY `store_id` (`store_id`) USING BTREE,
KEY `extract_type` (`extract_type`) USING BTREE,
KEY `status` (`status`) USING BTREE,
KEY `add_time` (`add_time`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='门店提现表';



ALTER TABLE `eb_store_cart` ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id' AFTER `product_id`;
ALTER TABLE `eb_store_cart` ADD `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员id' AFTER `store_id`;

ALTER TABLE `eb_shipping_templates_free` ADD `value` VARCHAR(200) NOT NULL DEFAULT '' AFTER `type`;
ALTER TABLE `eb_shipping_templates_no_delivery` ADD `value` VARCHAR(200) NOT NULL DEFAULT '' AFTER `city_id`;
ALTER TABLE `eb_shipping_templates_region` ADD `value` VARCHAR(200) NOT NULL DEFAULT '' AFTER `type`;
ALTER TABLE `eb_user_address` ADD `street` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '所在镇/街道' AFTER `city`;

-- 修改店员ID
ALTER TABLE `eb_store_order`  ADD `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID'  AFTER `store_id`;
ALTER TABLE `eb_store_order`  ADD `user_location` VARCHAR(30) NOT NULL DEFAULT '' COMMENT '用户地址定位'  AFTER `user_address`;


ALTER TABLE `eb_user` ADD `bar_code` VARCHAR(32) NOT NULL DEFAULT '' COMMENT '条形码值' AFTER `uniqid`;
ALTER TABLE `eb_user` ADD `rand_code` INT(6) NOT NULL DEFAULT '0' COMMENT '随机code，用于确认余额支付' AFTER `bar_code`;



-- 门店流水
CREATE TABLE `eb_store_finance_flow` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
  `uid` int(11) NOT NULL DEFAULT '0' COMMENT '用户id',
  `staff_id` int(11) NOT NULL DEFAULT '0' COMMENT '店员id',
  `order_id` varchar(20) NOT NULL DEFAULT '' COMMENT '交易单号',
  `link_id` varchar(50) NOT NULL DEFAULT '' COMMENT '关联订单',
  `pm` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0 = 支出 1 = 获得',
  `number` decimal(8,2) NOT NULL DEFAULT '0.00' COMMENT '明细',
  `type` varchar(50) NOT NULL DEFAULT '' COMMENT '交易类型(1:支付订单,2,门店订单,3,订单手续费,4:退款订单,5:充值返点,6:付费会员返点,7:充值订单,8:付费订单,9:收银订单,10:核销订单,11:分配订单)',
  `pay_type` varchar(20) NOT NULL DEFAULT '' COMMENT '支付方式',
  `pay_price` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '实际支付金额',
  `total_price` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '订单总金额',
  `rate` SMALLINT(3) NOT NULL DEFAULT '0' COMMENT '费率',
  `trade_type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1:流水，2：交易',
  `remark` varchar(512) NOT NULL DEFAULT '' COMMENT '备注',
  `mark` varchar(255) NOT NULL DEFAULT '' COMMENT '门店备注',
  `trade_time` int(11) NOT NULL DEFAULT '0' COMMENT '交易时间',
  `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
  `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='门店资金流水表';


-- svip订单
ALTER TABLE `eb_other_order`  ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id'  AFTER `id`;
ALTER TABLE `eb_other_order`  ADD `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID'  AFTER `store_id`;

ALTER TABLE `eb_store_product_attr_value` ADD `sum_stock` INT(11) NOT NULL DEFAULT '0' COMMENT '平台库存+门店库存总和' AFTER `stock`;

UPDATE `eb_store_product_attr_value` SET `sum_stock`=`stock`;

ALTER TABLE `eb_system_config` ADD `is_store` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '0=总后台,1=门店' AFTER `id`;

ALTER TABLE `eb_system_config_tab` ADD `is_store` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '0=总后台,1=门店' AFTER `id`;

INSERT INTO `eb_system_config_tab` (`id`, `is_store`, `pid`, `title`, `eng_title`, `status`, `info`, `icon`, `type`, `sort`) VALUES
(79, 1, 65, '门店小票打印', 'store_printing_deploy', 1, 0, 'logo-buffer', 0, 0),
(80, 0, 0, '门店财务设置', 'store_finance', 1, 0, '', 2, 0),
(81, 0, 80, '手续费', 'store_order_rate', 1, 0, '', 2, 0),
(82, 0, 80, '提现设置', 'store_extract', 1, 0, '', 2, 0),
(83, 1, 65, '门店电子面单', 'store_electronic_sheet', 1, 0, '', 0, 0),
(84, 0, 65, '统计', 'system_statistics', 1, 0, '', 0, 0);

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(378, 1, 'store_terminal_number', 'text', 'input', 79, '', 1, '', 100, 0, '\"\"', '终端号', '易联云打印机终端号', 0, 1),
(379, 1, 'store_printing_client_id', 'text', 'input', 79, '', 1, '', 100, 0, '\"\"', '应用ID', '易联应用ID', 0, 1),
(380, 1, 'store_printing_api_key', 'text', 'input', 79, '', 1, '', 100, 0, '\"\"', '应用密钥', '易联应用密钥', 0, 1),
(381, 1, 'store_develop_id', 'text', 'input', 79, '', 1, '', 100, 0, '\"\"', '用户ID', '易联云开发者ID', 0, 1),
(382, 1, 'store_pay_success_printing_switch', 'radio', '', 79, '1=>开\n0=>关', 1, '', 0, 0, '\"\"', '小票打印开关', '支付成功自动小票打印功能，需要购买易联云K4无线打印机', 0, 1),
(383, 1, 'store_config_export_id', 'text', 'input', 83, '', 0, '', 0, 0, 'null', '快递公司', '快递公司', 0, 0),
(384, 1, 'store_config_export_temp_id', 'text', 'input', 83, '', 0, '', 0, 0, '\"42bd223a11194ad3b9be6462f075299a\"', '快递模板', '快递模板', 0, 0),
(385, 1, 'store_config_export_to_name', 'text', 'input', 83, '', 0, '', 100, 0, '\"\\u53ef\\u4e50\\u9e21\"', '发货人姓名', '快递面单发货人姓名', 0, 1),
(386, 1, 'store_config_export_to_tel', 'text', 'input', 83, '', 0, '', 100, 0, '\"19098798767\"', '发货人电话', '快递面单发货人电话', 0, 1),
(387, 1, 'store_config_export_to_address', 'text', 'input', 83, '', 0, '', 100, 0, '\"\\u9655\\u897f\\u897f\\u5b89\\u672a\\u592e\\u533a\\u897f\\u54b8\\u8def110\\u53f7\"', '发货人详细地址', '快递面单发货人详细地址', 0, 1),
(388, 1, 'store_config_export_siid', 'text', 'input', 83, '', 0, '', 100, 0, '\"\"', '电子面单打印机编号', '请购买快递100电子面单打印机，淘宝地址：https://m.tb.cn/h.437NvI0 官网：https://www.kuaidi100.com/cloud/print/cloudprinterSecond.shtml', 0, 1),
(389, 1, 'store_config_export_open', 'radio', '', 83, '1=>打开\r\n0=>关闭', 0, '', 0, 0, '1', '电子面单是否开启', '电子面单是否开启', 111, 1),
(390, 0, 'store_cashier_order_rate', 'text', 'input', 81, '', 1, '', 100, 0, '\"\"', '收银订单费率', '收银订单费率', 0, 1),
(391, 0, 'store_self_order_rate', 'text', 'input', 81, '', 1, '', 100, 0, '\"\"', '分配订单费率', '平台分配给门店订单费率', 0, 1),
(392, 0, 'store_writeoff_order_rate', 'text', 'input', 81, '', 1, '', 100, 0, '\"\"', '核销订单费率', '核销订单费率', 0, 1),
(393, 0, 'store_recharge_order_rate', 'text', 'input', 81, '', 0, '', 100, 0, '\"\"', '充值订单返点', '充值订单返点', 0, 1),
(394, 0, 'store_svip_order_rate', 'text', 'input', 81, '', 1, '', 100, 0, '\"\"', '购买付费会员返点', '购买付费会员返点', 0, 1),
(395, 0, 'store_extract_min_price', 'text', 'input', 82, '', 1, '', 100, 0, '\"\"', '最低提现金额', '最低提现金额', 0, 1),
(396, 0, 'store_extract_max_price', 'text', 'input', 82, '', 1, '', 100, 0, '\"\"', '最高提现金额', '最高提现金额', 0, 1),
(397, 0, 'system_statistics', 'textarea', '', 84, '', 1, '', 100, 5, '\"\"', '代码统计', '代码统计', 0, 1);




-- 微信卡券表
CREATE TABLE `eb_wechat_card` (
    `id` int(10) NOT NULL AUTO_INCREMENT,
    `card_id` varchar(50) NOT NULL DEFAULT '' COMMENT '卡券ID（微信返回）',
    `card_type` varchar(20) NOT NULL DEFAULT 'member_card' COMMENT '卡券类型：默认会员卡',
    `code_type` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '码类型',
    `brand_name` varchar(50) NOT NULL DEFAULT '' COMMENT '商户名称',
    `title` varchar(50) NOT NULL DEFAULT '' COMMENT '卡券名称',
    `color` VARCHAR(15) NOT NULL DEFAULT '' COMMENT '颜色',
    `notice` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '卡券使用提醒',
    `description` varchar(255) NOT NULL DEFAULT '' COMMENT '描述',
    `center_title` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '卡券中部居中的按钮，仅在卡券激活后且可用状态 时显示',
    `center_sub_title` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '显示在入口下方的提示语 ， 仅在卡券激活后且可用状态时显示',
    `center_url` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '顶部居中的url ，仅在卡券激活后且可用状态时显示',
    `service_phone` varchar(30) NOT NULL DEFAULT '' COMMENT '联系方式',
    `logo_url` varchar(255) NOT NULL DEFAULT '' COMMENT 'logo URL',
    `background_pic_url` varchar(255) NOT NULL DEFAULT '' COMMENT '背景图',
    `prerogative` TEXT NOT NULL COMMENT '特权说明',
    `especial` LONGTEXT NOT NULL COMMENT '特别追加参数',
    `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
    `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
    `add_time` int(10) NOT NULL COMMENT '添加时间',
    PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='微信卡券表';


-- 门店配置
CREATE TABLE `eb_store_config` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '' COMMENT '配置key',
  `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
  `value` VARCHAR(2000) NOT NULL DEFAULT '' COMMENT '值' ,
  `add_time` int(11) NOT NULL COMMENT '添加时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `key` (`key_name`,`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- 用户领取卡券
CREATE TABLE `eb_user_card` (
    `id` INT(10) NOT NULL AUTO_INCREMENT ,
    `uid` INT(10) NOT NULL DEFAULT '0' COMMENT 'UID' ,
    `spread_uid` INT(10) NOT NULL DEFAULT '0' COMMENT '推广用户uid',
    `wechat_card_id` INT(10) NOT NULL DEFAULT '0' COMMENT 'wechat_card表主键',
    `card_id` VARCHAR(50) NOT NULL DEFAULT '' COMMENT 'card_id',
    `code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '会员卡号',
    `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID',
    `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID',
    `openid` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '微信openid',
    `is_submit` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否激活',
    `submit_time` INT(10) NOT NULL DEFAULT '0' COMMENT '激活时间',
    `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
    `del_time` INT(10) NOT NULL DEFAULT '0' COMMENT '删除时间',
    `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='用户领取卡券';

ALTER TABLE `eb_system_log` ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id' AFTER `id`;

ALTER TABLE `eb_other_order` ADD `remarks` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '备注' AFTER `money`;
ALTER TABLE `eb_user_recharge` ADD `remarks` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '备注' AFTER `channel_type`;

ALTER TABLE `eb_diy`  ADD `menu_status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '个人中心菜单样式'  AFTER `my_banner_status`;
ALTER TABLE `eb_diy`  ADD `service_status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '商家样式'  AFTER `menu_status`;

update `eb_system_group` set `fields` = '[{\"name\":\"\\u83dc\\u5355\\u540d\",\"title\":\"name\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u56fe\\u6807(48*48)\",\"title\":\"pic\",\"type\":\"upload\",\"param\":\"\"},{\"name\":\"\\u8df3\\u8f6c\\u8def\\u5f84\",\"title\":\"url\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u83dc\\u5355\",\"title\":\"type\",\"type\":\"radio\",\"param\":\"1=>\\u6211\\u7684\\u670d\\u52a1\\n2=>\\u5546\\u5bb6\\u7ba1\\u7406\"}]' where `config_name` = 'routine_my_menus';

INSERT INTO `eb_system_group_data` (`id`, `gid`, `value`, `add_time`, `sort`, `status`) VALUES
(382, 54, '{\"name\":{\"type\":\"input\",\"value\":\"\\u95e8\\u5e97\\u4e2d\\u5fc3\"},\"pic\":{\"type\":\"upload\",\"value\":\"\\/uploads\\/system\\/5379f202109230908215868.png\"},\"url\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/store\\/index\"},\"type\":{\"type\":\"radio\",\"value\":\"2\"}}', 1634803318, 4, 1),
(383, 54, '{\"name\":{\"type\":\"input\",\"value\":\"\\u914d\\u9001\\u5458\"},\"pic\":{\"type\":\"upload\",\"value\":\"\\/uploads\\/system\\/0a73f202109230908134790.png\"},\"url\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/distribution\\/index\"},\"type\":{\"type\":\"radio\",\"value\":\"2\"}}', 1634803318, 3, 1),
(384, 54, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5e97\\u5458\\u63a8\\u5e7f\\u7801\"},\"pic\":{\"type\":\"upload\",\"value\":\"\\/uploads\\/system\\/store_spread.png\"},\"url\":{\"type\":\"input\",\"value\":\"\\/pages\\/store_spread\\/index\"},\"type\":{\"type\":\"radio\",\"value\":\"2\"}}', 1631500428, 4, 1);

ALTER TABLE `eb_store_extract` ADD `voucher_image` VARCHAR(256) NOT NULL DEFAULT '' COMMENT '转账凭证' AFTER `fail_time`, ADD `voucher_title` VARCHAR(256) NOT NULL DEFAULT '' COMMENT '转账说明' AFTER `voucher_image`;

-- 删除短信配置
DELETE FROM `eb_system_config_tab` where `eng_title` = 'short_letter_switch';
-- 删除短信配置
DELETE FROM `eb_system_config` where 'menu_name' in ('lower_order_switch','deliver_goods_switch','confirm_take_over_switch','admin_lower_order_switch','admin_pay_success_switch','admin_refund_switch','admin_confirm_take_over_switch','price_revision_switch','unpaid_order_switch');


--
-- 表的结构 `eb_store_user`
--

CREATE TABLE IF NOT EXISTS `eb_store_user` (
    `id` int(10) NOT NULL,
    `store_id` int(10) NOT NULL DEFAULT '0' COMMENT '门店id',
    `uid` int(10) NOT NULL DEFAULT '0' COMMENT '平台关联用户uid',
    `label_id` text NOT NULL COMMENT '用户标签',
    `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    KEY `store_id` (`store_id`) USING BTREE,
    KEY `uid` (`uid`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- 表的结构 `eb_store_branch_product`
--

CREATE TABLE IF NOT EXISTS `eb_store_branch_product` (
   `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'id',
   `product_id` int(11) NOT NULL DEFAULT '0' COMMENT '商品id',
   `image` varchar(255) NOT NULL DEFAULT '' COMMENT '商品图片',
   `store_name` varchar(128) NOT NULL DEFAULT '' COMMENT '商品名称',
   `store_info` varchar(255) NOT NULL DEFAULT '' COMMENT '商品简介',
   `keyword` varchar(255) NOT NULL DEFAULT '' COMMENT '关键字',
   `bar_code` varchar(15) NOT NULL DEFAULT '' COMMENT '商品条码（一维码)',
   `cate_id` varchar(64) NOT NULL DEFAULT '' COMMENT '分类id',
   `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
   `sales` int(11) NOT NULL DEFAULT '0' COMMENT '销量',
   `stock` int(11) NOT NULL DEFAULT '0' COMMENT '库存',
   `sort` int(10) NOT NULL DEFAULT '0',
   `label_id` varchar(50) NOT NULL DEFAULT '' COMMENT '标签id',
   `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
   `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
   PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='门店商品辅助表';

--
-- 表的结构 `eb_store_branch_product_attr_value`
--

CREATE TABLE IF NOT EXISTS `eb_store_branch_product_attr_value` (
    `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'id',
    `product_id` int(11) NOT NULL DEFAULT '0' COMMENT '商品id',
    `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
    `unique` char(8) NOT NULL DEFAULT '' COMMENT '唯一值',
    `sales` int(10) NOT NULL DEFAULT '0' COMMENT '销量',
    `stock` int(10) NOT NULL DEFAULT '0' COMMENT '库存',
    `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '类型',
    `bar_code` varchar(50) NOT NULL DEFAULT '' COMMENT '条形码',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='门店商品属性值辅助表';

-- 添加产品推荐
ALTER TABLE `eb_store_product` ADD `recommend_list` VARCHAR(256) NOT NULL DEFAULT '' COMMENT '推荐产品' AFTER `command_word`;

-- 门店商品上下架
ALTER TABLE `eb_store_branch_product` ADD `is_show` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '上下架' AFTER `label_id`;

-- 增加索引
ALTER TABLE `eb_system_config` ADD INDEX(`menu_name`);
ALTER TABLE `eb_system_store_staff` ADD INDEX (`uid`, `status`, `is_del`, `order_status`);
ALTER TABLE `eb_user` ADD INDEX (`phone`, `user_type`);
ALTER TABLE `eb_store_order` ADD INDEX (`uid`, `pid`, `paid`, `status`, `refund_status`, `is_del`);
ALTER TABLE `eb_user_bill` ADD INDEX (`category`, `type`, `status`, `uid`);
ALTER TABLE `eb_store_product_log` ADD INDEX (`uid`, `type`);
ALTER TABLE `eb_agent_level` ADD INDEX (`status`, `is_del`);

-- 客服配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(398, 0, 'customer_type', 'radio', '', 69, '0=>智慧客服系统\n1=>拨打电话\n2=>跳转链接', 0, '', 0, 0, '0', '客服类型', '客服类型', 0, 1),
(399, 0, 'customer_url', 'text', 'input', 69, '', 0, '', 100, 0, '\"\"', '客服链接', '客服链接', 0, 1),
(400, 0, 'customer_phone', 'text', 'input', 69, '', 0, '', 100, 0, '\"\"', '客服电话', '客服电话', 0, 1);

-- 用户地址判断升级
ALTER TABLE `eb_user_address` ADD `upgrade` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '判断升级' AFTER `add_time`;

-- 模板消息表
ALTER TABLE `eb_template_message` ADD `notification_id` int(11) NOT NULL DEFAULT '0' COMMENT '模版通知场景ID'  AFTER `id`;
ALTER TABLE `eb_template_message` ADD `example` varchar(300) NOT NULL DEFAULT '' COMMENT '模版示例'  AFTER `content`;
