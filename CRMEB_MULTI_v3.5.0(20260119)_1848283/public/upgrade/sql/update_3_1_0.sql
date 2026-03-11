-- 防火墙设置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, 0, 'param_filter_type', 'radio', '', 0, '1=>关闭\n2=>拦截\n3=>过滤', 1, '', 0, 0, '\"3\"', '防火墙开关', '关闭：不验证请求数据；拦截：若非法请求则返回错误；过滤：过滤掉非法参数，程序继续执行', 0, 1),
(NULL, 0, 'param_filter_data', 'text', 'input', 0, '', 0, '', 0, 0, '\"L1wuXC4vCi9cPFw\\/LwovXGJvclxiLio9LiovaQovKHNlbGVjdFtcc1xTXSo\\/KShmcm9tfGxpbWl0KS9pCi8odW5pb25bXHNcU10qP3NlbGVjdCkvaQovKGhhdmluZ3x1cGRhdGV4bWx8ZXh0cmFjdHZhbHVlKS9pCi9zbGVlcFwoKFxzKikoXGQqKShccyopXCkvaQovYmVuY2htYXJrXCgoLiopXCwoLiopXCkvaQovYmFzZTY0X2RlY29kZVwoL2kKLyg\\/OmZyb21cVytpbmZvcm1hdGlvbl9zY2hlbWFcVykvaQovKD86Y3VycmVudF98dXNlcnxkYXRhYmFzZXxzY2hlbWF8Y29ubmVjdGlvbl9pZClccypcKC9pCi8oPzpldGNcL1xXKnBhc3N3ZCkvaQovaW50byhccyspKD86ZHVtcHxvdXQpZmlsZVxzKi9pCi9ncm91cFxzK2J5LitcKC9pCi8oPzpkZWZpbmV8ZXZhbHxmaWxlX2dldF9jb250ZW50c3xpbmNsdWRlfHJlcXVpcmV8cmVxdWlyZV9vbmNlfHNoZWxsX2V4ZWN8cGhwaW5mb3xzeXN0ZW18cGFzc3RocnV8cHJlZ19cdyt8ZXhlY3V0ZXxlY2hvfHByaW50fHByaW50X3J8dmFyX2R1bXB8KGZwKW9wZW58YWxlcnR8c2hvd21vZGFsZGlhbG9nKVwoL2kKLyhnb3BoZXJ8ZG9jfHBocHxnbG9ifGZpbGV8cGhhcnx6bGlifGZ0cHxsZGFwfGRpY3R8b2dnfGRhdGEpXDpcL1wvL2kKL1wkXyhHRVR8UE9TVHxDT09LSUV8RklMRVN8U0VTU0lPTnxFTlZ8R0xPQkFMU3xTRVJWRVIpXFsvaQovPChpZnJhbWV8c2NyaXB0fGJvZHl8aW1nfGxheWVyfGRpdnxtZXRhfHN0eWxlfGJhc2V8b2JqZWN0fGlucHV0KS9pCi8ob25tb3VzZW92ZXJ8b25lcnJvcnxvbmxvYWR8b25jbGljaylcPS9pCi9cfFx8Lio\\/KD86bHN8cHdkfHdob2FtaXxsbHxpZmNvbmZpZ3xpcGNvbmZpZ3wmJnxjaG1vZHxjZHxta2RpcnxybWRpcnxjcHxtdikvaQovXHNhbmRccysuKj0uKi9p\"', '防火墙设置', '多个参数用回车换行分隔', 0, 1);

-- 增加系统密码设置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, 0, 'system_password_length', 'text', 'input', 26, '', 0, '', 100, 0, '6', '密码长度', '限定设置密码的最小长度', 0, 1),
(null, 0, 'system_password_type', 'radio', '', 26, '1=>数字\n2=>字母\n3=>数字+字母\n4=>数字+字母+特殊符号', 0, '', 0, 0, '3', '密码类型', '设置密码类型需要的字符类型', 0, 1),
(NULL, 0, 'system_login_error_num', 'text', 'input', 26, '', 0, '', 100, 0, '3', '登录错误次数', '登录错误次数超过就是暂时锁定登录账户', 0, 1),
(NULL, 0, 'system_login_lock_time', 'text', 'input', 26, '', 0, '', 100, 0, '300', '密码错误锁定时间', '登录错误次数超过，锁定登录账户时间（秒）', 0, 1);

-- 增加线下支付配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(null, 0, 'offline_pay_type', 'radio', '', 29, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '仅到店核销', '开启：配送方式选择（到店核销），才可选择线下支付；关闭：所有配送方式均可选择线下支付', 0, 1);

-- 增加客户归属配置分类
INSERT INTO `eb_system_config_tab` (`id`, `is_store` ,`pid`, `title`, `eng_title`, `status`, `info`, `icon`, `type`, `sort`) VALUES
(null, 0, 0, '客户归属配置', 'belong', '1', '0', '', '0', '0'),
(null, 0, 65, '阿里云配置', 'sms_aliyun', 1, 0, '', 0, 0);

-- 增加客户归属设置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(null, 0, 'belong_store_salesman', 'radio', '', 92, '1=>开启\n0=>关闭', 0, '', 0, 0, '1', '专属导购对应门店', '绑定专属导购后，将专属导购的门店作为用户的归属门店', 0, 1),
(null, 0, 'belong_store_svip', 'radio', '', 92, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '开通付费会员门店', '用户开通付费会员卡的门店，设置该用户的归属门店', 0, 1),
(null, 0, 'belong_store_order', 'radio', '', 92, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '下单门店', '用户下单门店，设为该用户的归属门店', 0, 1),
(null, 0, 'belong_store_spread', 'radio', '', 92, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '推广上级对应门店', '用户绑定上级分销员后，将上级分销员的归属门店设为该用户的归属门店', 0, 1),
(null, 0, 'belong_store_unbind_status', 'radio', '', 92, '1=>开启\n0=>关闭', 0, '', 0, 0, '1', '绑定/换绑专属导购', '客户绑定/换绑专属导购后，该用户的归属门店将变更为专属导购所在门店', 0, 1),
(null, 0, 'belong_store_change_svip', 'radio', '', 92, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '开通付费会员卡', '用户开通付费会员卡，归属门店将变更为开通会员卡的门店', 0, 1);

-- 增加网店运营模式设置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, '0', 'shop_operation_type', 'radio', '', '5', '1=>多门店+平台模式\r\n2=>单门店+平台模式\r\n3=>单店模式', 0, '', '0', '0', '1', '模式设置', '多门店+平台模式：商城显示平台商品，用户可通过门店列表进入门店主页；单门店+平台模式：商城显示单一门店与平台商品，单店模式：商城显示门店商品，平台只做统一管理，门店由进店规则判定', '0', '1');

-- 增加用户进店规则设置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, 0, 'user_entry_rules', 'text', 'input', 92, '', 0, '', 100, 0, '[{\"name\":\"user_param_store\",\"is_use\":1,\"is_cache\":true,\"cache_time\":4,\"collapse\":true,\"contentHeight\":140},{\"name\":\"user_belong_store\",\"is_change_store\":true,\"is_use\":1,\"collapse\":true,\"contentHeight\":92},{\"name\":\"user_visit_store\",\"is_use\":1,\"is_alone\":false,\"collapse\":true,\"contentHeight\":92},{\"name\":\"user_locate_store\",\"is_use\":1,\"is_region_alone\":false,\"collapse\":true,\"contentHeight\":92},{\"name\":\"default_store\",\"is_use\":1,\"default_type\":1,\"store_id\":7,\"url\":\"\\/pages\\/annex\\/special\\/index?id=5\",\"collapse\":true,\"contentHeight\":107},{\"name\":\"region_recommend_store\",\"is_use\":0,\"region_id\":[[39374],[39374,39737]],\"store_id\":1,\"collapse\":true,\"contentHeight\":155}]', '用户进店规则设置', '用户进店规则设置：控制用户访问首页看到门店以及相关商品', 0, 1);

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, 0, 'sms_type', 'radio', '', 18, '0=>一号通\n1=>阿里云', 0, '', 0, 0, '0', '短信类型', '短信类型，选择发送的短信类型', 0, 1),
(NULL, 0, 'aliyun_AccessKeyId', 'text', 'input', 94, '', 1, '', 100, 0, '', 'AccessKeyId', '阿里云AccessKeyId', 0, 1),
(NULL, 0, 'aliyun_AccessKeySecret', 'text', 'input', 94, '', 1, '', 100, 0, '', 'AccessKeySecret', '阿里云AccessKeySecret', 0, 1),
(NULL, 0, 'aliyun_RegionId', 'text', 'input', 94, '', 1, '', 100, 0, '\"\"', 'RegionId', '阿里云RegionId', 0, 1),
(NULL, 0, 'aliyun_SignName', 'text', 'input', 94, '', 1, '', 100, 0, '', '短信签名', '短信签名', 0, 1);

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, 0, 'image_thumb_status', 'radio', '', 71, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '是否开启缩略图', '图片缩略图是否开启', 30, 1);

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, 0, 'store_brokerage_apply', 'radio', '', 76, '1=>开启\n0=>关闭', 1, '', 0, 0, '0', '分销权限申请开关', '在指定分销的模式下，此项开启之后，移动端个人中心显示申请分销的按钮，用户可以提交申请，后台审核通过开启分销权限', 0, 1);

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(NULL, '0', 'whole_free_shipping', 'radio', '', 26, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '全场包邮', '开启全场包邮', 0, 1);

-- 商品表修改
ALTER TABLE `eb_store_product` ADD `settle_price` DECIMAL(10,2) NOT NULL DEFAULT '0.00' COMMENT '结算价'  AFTER `price`;
ALTER TABLE `eb_store_product` ADD `store_cate_id` varchar(64) NOT NULL DEFAULT '' COMMENT '门店商品分类id' AFTER `cate_id`;
-- 供应商商品仅适用平台
UPDATE `eb_store_product` set `applicable_type` = 0 where `type` = 2;

-- 门店
ALTER TABLE `eb_system_store` ADD `delivery_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '配送类型1:门店配送+到店自提2门店配送3到店核销' AFTER `is_del`;
ALTER TABLE `eb_system_store` ADD `use_system_money` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '使用平台余额1:开启0:关闭' AFTER `product_status`;
ALTER TABLE `eb_system_store` ADD `product_category_status` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '自建商品分类1:开启0:关闭' AFTER `product_verify_status`;
ALTER TABLE `eb_system_store` ADD `is_alone` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否门店隔离1:是0:否' AFTER `product_category_status`;
ALTER TABLE `eb_system_store` ADD `region_id` INT(10) NOT NULL DEFAULT '0' COMMENT '所属区域ID' AFTER `type`;
ALTER TABLE `eb_system_store` ADD `is_region_alone` INT(10) NOT NULL DEFAULT '0' COMMENT '所属区域是否隔离' AFTER `is_alone`;

-- 支持自提的门店
UPDATE `eb_system_store` set `delivery_type` = 1 where `is_store` = 1;
-- 不支持自提的门店
UPDATE `eb_system_store` set `delivery_type` = 2 where `is_store` = 0;
-- 历史门店处理
UPDATE `eb_system_store` set `product_category_status` = 0, `use_system_money` = 1;

-- 用户表
ALTER TABLE `eb_user` ADD `salesman_id` INT(10) NOT NULL DEFAULT '0' COMMENT '专属导购ID' AFTER `is_newcomer`;
ALTER TABLE `eb_user` ADD `belong_store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '归属门店ID' AFTER `salesman_id`;

-- 用户表修改
ALTER TABLE `eb_user` ADD `cardholder` varchar(64) NOT NULL DEFAULT '' COMMENT '持卡人';
ALTER TABLE `eb_user` ADD `bank_code` varchar(32) NOT NULL DEFAULT '0' COMMENT '银行卡';
ALTER TABLE `eb_user` ADD `wechat_account` varchar(64) NOT NULL DEFAULT '' COMMENT '微信账号';
ALTER TABLE `eb_user` ADD `alipay_name` varchar(64) NOT NULL DEFAULT '' COMMENT '支付宝姓名';
ALTER TABLE `eb_user` ADD `alipay_account` varchar(64) NOT NULL DEFAULT '' COMMENT '支付宝账号';

-- 商品分类表
ALTER TABLE `eb_store_product_category` ADD `sync_cate_id` int(11) NOT NULL DEFAULT '0' COMMENT '同步分类ID' AFTER `relation_id`;

ALTER TABLE `eb_store_product_category` CHANGE `pic` `pic` VARCHAR(255) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '图标';

UPDATE `eb_page_link` set `url` = '/pages/activity/coupon/index', `param` = '/pages/activity/coupon/index' where `url` = '/pages/users/coupon/index';

-- 分销申请链接
INSERT INTO `eb_page_link` (`id`, `cate_id`, `type`, `name`, `url`, `param`, `example`, `status`, `sort`, `add_time`) VALUES
    (null, 5, 1, '分销申请', '/pages/users/distributor/apply', ' ', '/pages/users/distributor/apply', 1, 0, 1626837579);


-- 修改自定义链接
UPDATE `eb_page_category` SET `name` = '小程序连接' WHERE `name` = '自定义连接';

-- 悬浮菜单数据
INSERT INTO `eb_diy` (`id`, `version`, `name`, `title`, `cover_image`, `template_name`, `value`, `default_value`, `add_time`, `update_time`, `status`, `type`, `is_show`, `is_bg_color`, `is_bg_pic`, `is_diy`, `color_picker`, `bg_pic`, `bg_tab_val`, `is_del`, `order_status`, `my_banner_status`, `menu_status`, `service_status`) VALUES
(null, '', '悬浮窗', '悬浮窗可视化', '', 'suspended_window', '{\"is_show\":1,\"index\":1,\"shifting\":90,\"main_ago_image\":\"\\/statics\\/images\\/users\\/suspended_window_home.png\",\"main_after_image\":\"\",\"button\":[{\"img\":\"\\/statics\\/images\\/users\\/suspended_window_index.png\",\"url\":\"\\/pages\\/index\\/index\"},{\"img\":\"\\/statics\\/images\\/users\\/suspended_window_cate.png\",\"url\":\"\\/pages\\/goods_cate\\/goods_cate\"},{\"img\":\"\\/statics\\/images\\/users\\/suspended_window_collect.png\",\"url\":\"\\/pages\\/users\\/user_goods_collection\\/index\"},{\"img\":\"\\/statics\\/images\\/users\\/suspended_window_cart.png\",\"url\":\"\\/pages\\/order_addcart\\/order_addcart\"}]}', NULL, 1722239573, 1728961352, 0, 3, 0, 0, 0, 0, '', '', 0, 0, 0, 1, 1, 1);

--
-- 门店区域表 `eb_system_store_region`
--
CREATE TABLE IF NOT EXISTS `eb_system_store_region` (
    `id` INT(10) NOT NULL AUTO_INCREMENT ,
    `name` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '区域名称' ,
    `province_id` LONGTEXT NULL DEFAULT NULL COMMENT '区域推荐省ID',
    `city_id` LONGTEXT NULL DEFAULT NULL COMMENT '区域推荐市ID',
    `area_id` LONGTEXT NULL DEFAULT NULL COMMENT '区域推荐区ID',
    `recommend_region` LONGTEXT NULL DEFAULT NULL COMMENT '推荐区域' ,
    `store_id` LONGTEXT NULL DEFAULT NULL COMMENT '区域门店ids' ,
    `sort` SMALLINT(5) NOT NULL DEFAULT '0' COMMENT '排序' ,
    `is_alone` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否隔离1:是0否' ,
    `is_show` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '状态' ,
    `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' ,
    `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '添加时间' ,
    PRIMARY KEY (`id`)
) ENGINE = InnoDB DEFAULT CHARSET=utf8 COMMENT='门店区域表';


--
-- 用户归属门店记录表 `eb_user_belong_store`
--
CREATE TABLE IF NOT EXISTS `eb_user_belong_store` (
    `id` INT(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
    `group` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '记录类型1：绑定2换绑' ,
    `type` varchar (100) NOT NULL DEFAULT 'order' COMMENT '归属绑定事件类型admin：管理员操作，order：门店下单，svip：开通会员卡，spread：绑定推广人',
    `uid` INT(10) NOT NULL DEFAULT '0' COMMENT '用户uid',
    `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店id',
    `staff_id` INT(10) NOT NULL DEFAULT '0' COMMENT '店员ID',
    `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '推广时间',
    KEY `uid` (`uid`) USING BTREE,
    KEY `store_id` (`store_id`) USING BTREE,
    KEY `staff_id` (`staff_id`) USING BTREE
) ENGINE = InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户归属门店记录表';


--
-- 表的结构 `eb_user_visit_store`
--

CREATE TABLE IF NOT EXISTS `eb_user_visit_store` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `uid` int(11) NOT NULL DEFAULT '0' COMMENT '用户uid',
    `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '访问门店ID',
    `ip` varchar(255) NOT NULL DEFAULT '' COMMENT '用户ip',
    `channel_type` varchar(255) NOT NULL DEFAULT '' COMMENT '用户访问端标识',
    `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '访问时间',
    PRIMARY KEY (`id`),
    KEY `time` (`add_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='用户访问门店表';

--
-- 表的结构 `eb_system_custom_menus`
--

CREATE TABLE IF NOT EXISTS `eb_system_custom_menus` (
    `id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
    `admin_id` int(10) NOT NULL DEFAULT '0' COMMENT '管理员ID',
    `name` varchar(50) NOT NULL DEFAULT '' COMMENT '菜单名称',
    `image` varchar(255) NOT NULL DEFAULT '' COMMENT '菜单图标',
    `url` varchar(255) NOT NULL DEFAULT '' COMMENT '菜单链接',
    `param` varchar(255) NOT NULL DEFAULT '' COMMENT '菜单参数',
    `is_show` TINYINT(1) NOT NULL DEFAULT '0'  COMMENT '是否选中',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='平台后台自定义快捷菜单';

INSERT INTO `eb_system_custom_menus` (`id`, `admin_id`, `name`, `image`, `url`, `param`, `is_show`, `add_time`) VALUES
(1, '0', '订单管理', '/statics/images/admin/quick1.png', '/order/list', '', '0', '1727250642'),
(2, '0', '售后管理', '/statics/images/admin/quick2.png', '/order/refund', '', '0', '1727250642'),
(3, '0', '商品管理', '/statics/images/admin/quick3.png', '/product/product_list', '', '0', '1727250642'),
(4, '0', '营销中心', '/statics/images/admin/quick4.png', '/marketing/home', '', '0', '1727250642'),
(5, '0', '用户管理', '/statics/images/admin/quick5.png', '/user/list', '', '1', '1727250642'),
(6, '0', '优惠券', '/statics/images/admin/quick6.png', '/marketing/store_coupon_issue/index', '', '1', '1727250642'),
(7, '0', '分销管理', '/statics/images/admin/quick7.png', '/agent/agent_manage/index', '', '1', '1727250642'),
(8, '0', '提现申请', '/statics/images/admin/quick8.png', '/finance/user_extract/index', '', '0', '1727250642'),
(9, '0', '消息配置', '/statics/images/admin/quick11.png', '/setting/notification/index', '', '1', '1727250642'),
(10, '0', '文章管理', '/statics/images/admin/quick12.png', '/cms/article/index', '', '1', '1727250642'),
(11, '0', '系统设置', '/statics/images/admin/quick13.png', '/setting/shop/base', '', '1', '1727250642');


--
-- 表修改 `eb_system_printer`
--
ALTER TABLE `eb_system_printer` ADD `yly_user_id` varchar(255) NOT NULL DEFAULT '' COMMENT '易联云用户id' AFTER `plat_type`;
ALTER TABLE `eb_system_printer` ADD `yly_app_id` varchar(255) NOT NULL DEFAULT '' COMMENT '易联云应用ID' AFTER `yly_user_id`;
ALTER TABLE `eb_system_printer` ADD `yly_app_secret` varchar(255) NOT NULL DEFAULT '' COMMENT '易联云应用密钥' AFTER `yly_app_id`;
ALTER TABLE `eb_system_printer` ADD `yly_sn` varchar(255) NOT NULL DEFAULT '' COMMENT '易联云终端号' AFTER `yly_app_secret`;
ALTER TABLE `eb_system_printer` ADD `fey_user` varchar(255) NOT NULL DEFAULT '' COMMENT '飞鹅云user' AFTER `yly_sn`;
ALTER TABLE `eb_system_printer` ADD `fey_ukey` varchar(255) NOT NULL DEFAULT '' COMMENT '飞鹅云ukey' AFTER `fey_user`;
ALTER TABLE `eb_system_printer` ADD `fey_sn` varchar(255) NOT NULL DEFAULT '' COMMENT '飞鹅云SN' AFTER `fey_ukey`;
ALTER TABLE `eb_system_printer` ADD `print_content` LONGTEXT NULL DEFAULT NULL COMMENT '打印内容' AFTER `fey_sn`;
ALTER TABLE `eb_system_printer` ADD `print_table_content` LONGTEXT NULL DEFAULT NULL COMMENT '桌码打印内容' AFTER `print_content`;
ALTER TABLE `eb_system_printer` ADD `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除' AFTER `status`;

--
-- 表修改 `eb_out_account`
--
ALTER TABLE `eb_out_account` ADD `password` varchar(255) NOT NULL COMMENT '明文密钥' AFTER `appsecret`;

--
-- 表修改 `eb_store_finance_flow`
--
ALTER TABLE `eb_store_finance_flow` ADD `take_time` int(11) NOT NULL DEFAULT '1727250642' COMMENT '完成时间' AFTER `trade_time`;

--
-- 表修改 `eb_supplier_flowing_water`
--
ALTER TABLE `eb_supplier_flowing_water` ADD `take_time` int(11) NOT NULL DEFAULT '1727250642' COMMENT '完成时间' AFTER `trade_time`;
--
-- 表修改 `eb_system_notification`
--
ALTER TABLE `eb_system_notification` ADD `sms_text` varchar(255) NOT NULL COMMENT '短信模版内容' AFTER `sms_id`;
ALTER TABLE `eb_system_notification` MODIFY column `sms_id` varchar (50) NOT NULL DEFAULT '' COMMENT '短信id';

UPDATE `eb_system_notification` set `sms_id` = '' where `sms_id` = 0;
UPDATE `eb_system_notification` set `sms_id` = '889611',`sms_text` = '您购买的商品已支付成功,支付金额{pay_price}元,订单号{order_id},感谢您的光临!为保证产品口感,订单按批次生产,您的货品会在下单后3~5天内发出,感谢您的理解与支持!' where `mark` = 'order_pay_success';
UPDATE `eb_system_notification` set `sms_id` = '440402',`sms_text` = '亲，您的订单{order_id},商品{store_name}已确认收货,感谢您的光临！' where `mark` = 'order_takever';
UPDATE `eb_system_notification` set `sms_id` = '440410',`sms_text` = '您的订单{order_id}，实际支付金额已被修改为{pay_price}。' where `mark` = 'price_revision';
UPDATE `eb_system_notification` set `sms_id` = '979010',`sms_text` = '您的订单{order_id}已同意退款,退款金额{refund_price}元。' where `mark` = 'order_refund';
UPDATE `eb_system_notification` set `sms_id` = '811355',`sms_text` = '您成功充值￥{price}，现剩余余额￥{now_money}元' where `mark` = 'recharge_success';
UPDATE `eb_system_notification` set `sms_id` = '979009',`sms_text` = '亲，您成功获得积分{gain_integral}，现有积分{integral}。' where `mark` = 'integral_accout';
UPDATE `eb_system_notification` set `sms_id` = '979008',`sms_text` = '亲，恭喜您成功获得佣金{brokerage_price}元。' where `mark` = 'order_brokerage';
UPDATE `eb_system_notification` set `sms_id` = '979007',`sms_text` = '亲，好腻害！你的朋友们已经帮你砍到底价了，商品名称{title}，底价{min_price}。' where `mark` = 'bargain_success';
UPDATE `eb_system_notification` set `sms_id` = '979006',`sms_text` = '亲，您已经成功拼团，拼团名称{title}，团长{nickname}，快去支付吧～' where `mark` = 'order_user_groups_success';
UPDATE `eb_system_notification` set `sms_id` = '980197',`sms_text` = '亲，您的拼团已经失败，拼团名称{title}。' where `mark` = 'send_order_pink_fial';
UPDATE `eb_system_notification` set `sms_id` = '979005',`sms_text` = '亲，您已成功参与拼团，拼团名称{title}。' where `mark` = 'open_pink_success';
UPDATE `eb_system_notification` set `sms_id` = '980195',`sms_text` = '亲，您的提现申请已经通过，{extract_number}元已经到账，请及时查收。' where `mark` = 'user_extract';
UPDATE `eb_system_notification` set `sms_id` = '979002',`sms_text` = '亲，您的提现申请被驳回，返回佣金{extract_number}元，有疑问可咨询商城客服哈～' where `mark` = 'user_balance_change';
UPDATE `eb_system_notification` set `sms_id` = '811356',`sms_text` = '亲，您充值的金额已退款,本次退款￥{refund_price}元' where `mark` = 'recharge_order_refund_status';
UPDATE `eb_system_notification` set `sms_id` = '979001',`sms_text` = '亲，您的订单{order_id}退款申请已被拒绝，有疑问可咨询商城客服哈～' where `mark` = 'send_order_refund_no_status';
UPDATE `eb_system_notification` set `sms_id` = '440407',`sms_text` = '{admin_name}管理员,您有一笔退款订单待处理，订单号{order_id}!' where `mark` = 'send_order_apply_refund';
UPDATE `eb_system_notification` set `sms_id` = '440405',`sms_text` = '{admin_name}管理员，您有一笔已支付的订单待处理，订单号为{order_id}！' where `mark` = 'admin_pay_success_code';
UPDATE `eb_system_notification` set `sms_id` = '441596',`sms_text` = '亲爱的用户{nickname}您的商品{store_name}，订单号{order_id}已发货，快递公司{delivery_name}，快递单号{delivery_id},请注意查收！' where `mark` = 'order_deliver_success';
UPDATE `eb_system_notification` set `sms_id` = '441596',`sms_text` = '亲爱的用户{nickname}您的商品{store_name}，订单号{order_id}已发货，请注意查收！' where `mark` = 'order_postage_success';
UPDATE `eb_system_notification` set `sms_id` = '979000',`sms_text` = '亲，您的拼团已取消，拼团名称{title}。' where `mark` = 'send_order_pink_clone';
UPDATE `eb_system_notification` set `sms_id` = '978999',`sms_text` = '亲，您已成功参与拼团，订单号是{order_id}，商品名称{title}。' where `mark` = 'can_pink_success';
UPDATE `eb_system_notification` set `sms_id` = '440408',`sms_text` = '{admin_name}管理员,您有一笔订单已经确认收货，订单号{order_id}!' where `mark` = 'send_admin_confirm_take_over';
UPDATE `eb_system_notification` set `sms_id` = '440409',`sms_text` = '您有未付款订单,订单号为:{order_id}，商品数量有限，请及时付款。' where `mark` = 'order_pay_false';
UPDATE `eb_system_notification` set `sms_id` = '849210',`sms_text` = '亲爱的用户，您的订单{order_id}已发货，卡密信息：{value}，请点击{url}查看详情！' where `mark` = 'kami_deliver_goods_code';
UPDATE `eb_system_notification` set `sms_id` = '687193',`sms_text` = '您的账号于{time}在{city}登录，上次登录地址为{login_city}，非本人登录请联系管理员或及时修改密码！' where `mark` = 'login_city_error';
UPDATE `eb_system_notification` set `sms_id` = '441596',`sms_text` = '亲爱的用户{nickname}您的商品{store_name}，订单号{order_id}已发货，请注意查收！' where `mark` = 'order_fictitious_success';
UPDATE `eb_system_notification` set `sms_id` = '947454',`sms_text` = '尊敬的顾客，您已成功核销商品： 商品名称：{store_name}; 核销日期：{write_time} 感谢您的支持！如有任何疑问，请联系我们的客服。' where `mark` = 'reminder_verification_status';
UPDATE `eb_system_notification` set `sms_id` = '947455',`sms_text` = '尊敬的顾客，您购买的商品{store_name} 已过期，过期日期：{end_time} 感谢您的支持！如有任何疑问，请联系我们的客服。' where `mark` = 'expiration_reminder';
UPDATE `eb_system_notification` set `sms_id` = '947456',`sms_text` = '尊敬的顾客，您购买的商品{store_name} 购买日期：{pay_time} 有效期至：{end_time} 请您尽快使用，以免商品过期。如有任何疑问，请联系我们的客服。感谢您的支持！' where `mark` = 'reminder_brink_death';
UPDATE `eb_system_notification` set `sms_id` = '984128',`sms_text` = '您好，您{date}提交的{supplier}供应商入驻申请已通过，供应商账号：{phone}, 密码：{pwd}，请前往{site_name}商城查看。' where `mark` = 'supplier_verify_success';
UPDATE `eb_system_notification` set `sms_id` = '984127',`sms_text` = '您好，您{date}提交的{supplier}供应商入驻申请审核未通过，请前往{site_name}商城—供应商入驻页面查看。' where `mark` = 'supplier_verify_fail';
UPDATE `eb_system_notification` set `sms_id` = '980181',`sms_text` = '亲，{site_name}提醒您，今日记得签到并领取奖励哦～' where `mark` = 'sign_remind_time';



INSERT INTO `eb_system_notification` (`id`, `mark`, `name`, `title`, `is_system`, `is_app`, `is_wechat`, `is_routine`, `is_sms`, `is_ent_wechat`, `system_title`, `system_text`, `app_id`, `wechat_id`, `routine_id`, `sms_id`, `sms_text`, `ent_wechat_text`, `variable`, `url`, `type`, `add_time`) VALUES
(NULL, 'verification_code_time', '短信验证码', '短信验证码', 0, 0, 0, 0, 1, 0, '短信验证码', '您的验证码是：{code}，有效期为{time}分钟。如非本人操作，可不予理会。', 0, '0', '0', '435250', '您的验证码是：{code}，有效期为{time}分钟。如非本人操作，可不予理会。', '', '', '', 1, 0);


ALTER TABLE `eb_store_promotions` CHANGE `give_product_unique` `give_product_unique` longtext NULL DEFAULT NULL COMMENT COMMENT '赠送商品规格唯一值';

ALTER TABLE `eb_store_order` ADD `is_user_del` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT '用户再次删除' AFTER `is_del`;
