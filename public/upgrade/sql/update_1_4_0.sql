INSERT INTO `eb_system_config_tab` (`id`, `pid`, `title`, `eng_title`, `status`, `info`, `icon`, `type`, `sort`) VALUES
(75, 5, '售后退款配置', 'refund_config', 1, 0, '', 0, 0),
(76, 9, '分销模式', 'brokerage_type', 1, 0, '', 2, 0),
(77, 9, '返佣设置', 'brokerage_set', 1, 0, '', 2, 0),
(78, 9, '提现设置', 'extract_set', 1, 0, '', 2, 0);

-- 增加分销推广佣金设置
INSERT INTO `eb_system_config` (`id`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(367, 'brokerage_user_status', 'radio', '', 77, '0=>关闭\n1=>开启', NULL, NULL, 100, NULL, '1', '推广用户返佣', '分销推广用户获取佣金', 94, 1),
(368, 'uni_brokerage_price', 'text', 'input', 77, NULL, NULL, NULL, 100, NULL, '\"2\"', '推广返佣单价', '分销推广佣金单价（每推广一个用户）', 93, 1),
(369, 'day_brokerage_price_upper', 'text', 'input', 77, NULL, NULL, '', 100, NULL, '\"20\"', '每日推广限额', '每日推广佣金上限（0:不发佣金-1:不限制；注最好是推广佣金单价的整数倍）', 92, 1),
(370, 'is_self_brokerage', 'radio', '', 77, '0=>关闭\n1=>开启', NULL, NULL, NULL, NULL, '0', '自购返佣', '是否开启自购返佣（开启：分销员自己购买商品，享受一级返佣，上级享受二级返佣； 关闭：分销员自己购买商品没有返佣）', 95, 1),
(371, 'store_brokerage_binding_status', 'radio', NULL, 76, '1=>永久\n2=>有效期\n3=>临时', NULL, NULL, 0, 0, '1', '绑定模式', '永久”一次绑定永久有效，“有效期”绑定后一段时间内有效，“临时”每一次扫码都会重新绑定关系', 96, 1),
(372, 'store_brokerage_binding_time', 'text', 'input', 76, NULL, NULL, NULL, 100, NULL, '30', '绑定有效期', '绑定有效期（绑定后N天内有效）', 95, 1),
(373, 'refund_name', 'text', 'input', 75, NULL, NULL, NULL, 100, NULL, '', '退货收货人姓名', '退货收货人姓名', 90, 1),
(374, 'refund_phone', 'text', 'input', 75, NULL, NULL, NULL, 100, NULL, '', '退货收货人电话', '退货收货人电话', 90, 1),
(375, 'refund_address', 'text', 'input', 75, NULL, NULL, NULL, 100, NULL, '', '退货收货人地址', '退货收货人地址', 90, 1);

-- 增加订单一、二分拥金额
ALTER TABLE `eb_store_order` ADD `two_brokerage` decimal(8,2) NOT NULL DEFAULT '0.00' COMMENT '二级返佣金额' AFTER `back_integral`;
ALTER TABLE `eb_store_order` ADD `one_brokerage` decimal(8,2) NOT NULL DEFAULT '0.00' COMMENT '一级返佣金额' AFTER `back_integral`;
ALTER TABLE `eb_store_order` ADD `spread_two_uid` int(10) NOT NULL DEFAULT '0' COMMENT '上上级推广人uid' AFTER `back_integral`;
ALTER TABLE `eb_store_order` ADD `spread_uid` int(10) NOT NULL DEFAULT '0' COMMENT '上级推广人uid' AFTER `back_integral`;
ALTER TABLE `eb_store_order` ADD `refund_type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '退款申请类型' AFTER `refund_status`;
ALTER TABLE `eb_store_order` ADD `refund_express` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '退货快递单号' AFTER `refund_type`;

-- 用户表分销等级
ALTER TABLE `eb_user` ADD `agent_level` INT(10) NOT NULL DEFAULT '0' COMMENT '分销等级' AFTER `level`;

-- 运费模板增加制定不送达
ALTER TABLE `eb_shipping_templates` ADD `no_delivery` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '指定不送达' AFTER `appoint`;

-- 记录用户推广关系表
CREATE TABLE `eb_user_spread` (
 `id` INT(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
 `uid` INT(10) NOT NULL DEFAULT '0' COMMENT '用户uid',
 `spread_uid` INT(10) NOT NULL DEFAULT '0' COMMENT '推广人uid',
 `spread_time` INT(10) NOT NULL DEFAULT '0' COMMENT '推广时间',
  KEY `uid` (`uid`) USING BTREE,
  KEY `spread_uid` (`spread_uid`) USING BTREE
) ENGINE = InnoDB DEFAULT CHARSET=utf8 COMMENT='用户推广关系表';


-- 运费模板指定不送达表
CREATE TABLE `eb_shipping_templates_no_delivery` (
 `id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
 `province_id` int(10) NOT NULL DEFAULT '0' COMMENT '省ID',
 `temp_id` int(10) NOT NULL DEFAULT '0' COMMENT '模板ID',
 `city_id` int(10) NOT NULL DEFAULT '0' COMMENT '城市ID',
 `uniqid` varchar(32) NOT NULL DEFAULT '' COMMENT '分组唯一值'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='运费模板指定不送达表';

-- 分销员等级表
CREATE TABLE `eb_agent_level` (
`id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
`name` varchar(50) NOT NULL DEFAULT '' COMMENT '等级名称',
`image` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '背景图',
`one_brokerage` smallint(5) NOT NULL DEFAULT '0' COMMENT '一级分拥比例',
`two_brokerage` smallint(5) NOT NULL DEFAULT '0' COMMENT '二级分拥比例',
`grade` smallint(5) NOT NULL DEFAULT '0' COMMENT '等级',
`status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
`is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
`add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='分销员等级表';

-- 分销员等级任务表
CREATE TABLE `eb_agent_level_task` (
`id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
`level_id` int(10) NOT NULL DEFAULT '0' COMMENT '分销等级id',
`name` varchar(50) NOT NULL DEFAULT '' COMMENT '任务名称',
`type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '任务类型',
`number` int(10) NOT NULL DEFAULT '0' COMMENT '任务限定数',
`desc` varchar(255) NOT NULL DEFAULT '' COMMENT '任务描述',
`is_must` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否必须达成0:其一1:所有',
`sort` smallint(5) NOT NULL DEFAULT '0' COMMENT '排序',
`status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
`is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
`add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='分销员等级任务表';

-- 分销员完成等级任务表记录表
CREATE TABLE `eb_agent_level_task_record` (
`id` INT(10) NOT NULL AUTO_INCREMENT ,
`uid` INT(10) NOT NULL DEFAULT '0' COMMENT '用户uid' ,
`level_id` INT(10) NOT NULL DEFAULT '0' COMMENT '等级id',
`task_id` INT(10) NOT NULL DEFAULT '0' COMMENT '任务id' ,
`status` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '状态' ,
`add_time` INT(10) NOT NULL DEFAULT '10' COMMENT '添加时间' ,
PRIMARY KEY (`id`)
) ENGINE = InnoDB COMMENT = '分销员完成等级任务表记录表';

-- 站内信通知表
CREATE TABLE `eb_message_system` (
`id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
`mark` varchar(50) NOT NULL DEFAULT '' COMMENT '标识',
`uid` int(11) UNSIGNED NOT NULL DEFAULT '0' COMMENT '用户ID',
`title` varchar(256) NOT NULL DEFAULT '' COMMENT '通知标题',
`content` varchar(512) NOT NULL DEFAULT '' COMMENT '通知内容',
`look` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否查看',
`type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1:普通用户，2：管理员',
`add_time` int(11) NOT NULL DEFAULT '0' COMMENT '通知时间',
`is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='系统通知';

-- 通知设置表
CREATE TABLE `eb_system_notification` (
`id` int(10) NOT NULL PRIMARY KEY AUTO_INCREMENT,
`mark` varchar(50) NOT NULL DEFAULT '' COMMENT '标识',
`name` varchar(50) NOT NULL DEFAULT '' COMMENT '通知类型',
`title` varchar(100) NOT NULL DEFAULT '' COMMENT '通知场景说明',
`is_system` tinyint(1) NOT NULL DEFAULT '0' COMMENT '站内信（0：不存在，1：开启，2：关闭）',
`is_app` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'APP推送（0：不存在，1：开启，2：关闭）',
`is_wechat` tinyint(1) NOT NULL DEFAULT '0' COMMENT '公众号模板消息（0：不存在，1：开启，2：关闭）',
`is_routine` tinyint(1) NOT NULL DEFAULT '0' COMMENT '小程序订阅消息（0：不存在，1：开启，2：关闭）',
`is_sms` tinyint(1) NOT NULL DEFAULT '0' COMMENT '发送短信（0：不存在，1：开启，2：关闭）',
`is_ent_wechat` tinyint(1) NOT NULL DEFAULT '0' COMMENT '企业微信群通知（0：不存在，1：开启，2：关闭）',
`system_title` varchar(256) NOT NULL DEFAULT '' COMMENT '站内信标题',
`system_text` varchar(512) NOT NULL DEFAULT '' COMMENT '系统消息id',
`app_id` int(11) NOT NULL DEFAULT '0' COMMENT 'app推送id',
`wechat_id` varchar(50) NOT NULL DEFAULT '0' COMMENT '模板消息id',
`routine_id` varchar(50) NOT NULL DEFAULT '0' COMMENT '订阅消息id',
`sms_id` int(11) NOT NULL DEFAULT '0' COMMENT '短信id',
`ent_wechat_text` varchar(512) NOT NULL DEFAULT '' COMMENT '企业微信消息',
`variable` varchar(256) NOT NULL DEFAULT '' COMMENT '变量',
`url` varchar(512) NOT NULL DEFAULT '' COMMENT '群机器人链接',
`type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '类型（1：用户，2：管理员）',
`add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='通知设置';

-- 通知设置表数据
INSERT INTO `eb_system_notification` (`id`, `mark`, `name`, `title`, `is_system`, `is_app`, `is_wechat`, `is_routine`, `is_sms`, `is_ent_wechat`, `system_title`, `system_text`, `app_id`, `wechat_id`, `routine_id`, `sms_id`, `ent_wechat_text`, `variable`, `url`, `type`, `add_time`) VALUES
(1, 'bind_spread_uid', '绑定推广关系', '注册完成给上级发送', 1, 1, 1, 1, 0, 0, '绑定下级通知', '恭喜，又一员猛将将永久绑定到您的团队，用户{nickname}加入您的队伍1', 0, 'OPENTM412814251', '3801', 0, '0', '{nikename}用户名', '', 1, 0),
(2, 'order_pay_success', '支付成功给用户发送', '支付成功给用户发送', 1, 1, 1, 1, 1, 0, '购买成功通知', '您购买的商品已支付成功，支付金额{pay_price}元，订单号{order_id},感谢您的光临！', 0, 'OPENTM207791277', '1476', 440396, '0', '{order_id}订单号,{total_num}商品总数,{pay_price}支付金额', '', 1, 0),
(3, 'order_takever', '确认收货提醒发送', '确认收货用户提醒发送', 1, 1, 1, 1, 1, 0, '确认收货通知', '亲，您的订单{order_id},商品{store_name}已确认收货,感谢您的光临！', 0, 'OPENTM413386489', '1481', 440402, '0', '{order_id}订单号,{store_name}商品名称', '', 1, 0),
(4, 'price_revision', '改价提醒发送', '改价给用户提醒发送', 1, 1, 0, 0, 1, 0, '改价通知', '您的订单{order_id}，实际支付金额已被修改为{pay_price}', 0, '0', '0', 440410, '0', '{order_id}订单号,{pay_price}订单金额', '', 1, 0),
(5, 'order_refund', '退款成功提醒发送', '退款给用户提醒发送', 1, 1, 1, 1, 0, 0, '退款成功通知', '您的订单{order_id}已同意退款,退款金额{refund_price}元。', 0, 'OPENTM410119152', '1451', 0, '0', '{order_id}订单号,{refund_price}退款金额,{pay_price}订单金额', '', 1, 0),
(7, 'recharge_success', '充值成功提醒发送', '充值成功给用户提醒发送', 1, 1, 0, 1, 0, 0, '充值成功通知', '您成功充值￥{price}，现剩余余额￥{now_money}元', 0, '0', '755', 0, '0', '{order_id}充值订单,{price}充值金额,{now_money}现有余额', '', 1, 0),
(8, 'integral_accout', '积分到账提醒发送', '积分到账给用户提醒发送', 1, 1, 0, 1, 0, 0, '积分到账通知', '亲，您成功获得积分{gain_integral}，现有积分{integral}', 0, '0', '335', 0, '0', '{order_id}订单号,{store_name}商品名称,{pay_price}支付金额,{gain_integral}获取积分,{integral}现有积分', '', 1, 0),
(9, 'order_brokerage', '佣金到账提醒发送', '佣金到账给用户提醒发送', 1, 1, 1, 1, 0, 0, '佣金到账通知', '亲，恭喜您成功获得积分{brokerage_price}元', 0, 'OPENTM402027183', '14403', 0, '0', '{goods_name}商品名称,{goods_price}商品金额,{brokerage_price}分佣金额', '', 1, 0),
(10, 'bargain_success', '砍价成功提醒发送', '砍价成功给用户提醒发送', 1, 1, 1, 1, 0, 0, '砍价成功通知', '亲，好腻害！你的朋友们已经帮你砍到底价了，商品名称{title}，底价{min_price}', 0, 'OPENTM410292733', '2727', 0, '0', '{title}活动名称{min_price}最低价', '', 1, 0),
(11, 'order_user_groups_success', '拼团成功提醒发送', '拼团成功给用户提醒发送', 1, 1, 1, 1, 0, 0, '拼团成功通知', '亲，您的拼团已经完成了，拼团名称{pink_title}，团长{nickname}', 0, 'OPENTM407456411', '3098', 0, '0', '{title}活动名称,{nickname}团长,{count}拼团人数,{pink_time}开团时间', '', 1, 0),
(12, 'send_order_pink_fial', '拼团失败提醒发送', '拼团失败给用户提醒发送', 1, 1, 1, 1, 0, 0, '拼团失败通知', '亲，您的拼团失败，活动名称{pink_title}', 0, 'OPENTM401113750', '3353', 0, '0', '{pink_title}活动名称{count}拼团人数', '', 1, 0),
(13, 'open_pink_success', '开团成功提醒发送', '开团成功给用户提醒发送', 1, 1, 1, 1, 0, 0, '开团成功通知', '亲，您已成功参与拼团，活动名称{pink_title}', 0, 'OPENTM414349441', '3353', 0, '0', '{pink_title}活动名称,{nickname}团长,{count}拼团人数,{pink_time}开团时间', '', 1, 0),
(14, 'user_extract', '提现成功提醒发送', '提现成功给用户提醒发送', 1, 1, 1, 1, 0, 0, '提现成功通知', '亲，您成功提现佣金{extract_number}元', 0, 'OPENTM405847076', '1470', 0, '0', '{extract_number}提现金额,{nickname}用户昵称,{date}提现时间', '', 1, 0),
(15, 'user_balance_change', '提现失败提醒发送', '提现失败给用户提醒发送', 1, 1, 1, 1, 0, 0, '提现失败通知', '亲，您发起的提现被驳回，返回佣金{extract_number}元', 0, 'OPENTM405847076', '1470', 0, '0', '{extract_number}提现金额,{nickname}用户昵称,{date}提现时间,{message}失败原因', '', 1, 0),
(16, 'recharge_order_refund_status', '充值退款提醒发送', '充值退款给用户提醒发送', 1, 1, 1, 1, 0, 0, '充值退款通知', '亲，您充值的金额已退款,本次退款{refund_price}元', 0, 'OPENTM410119152', '0', 0, '0', '{refund_price}退款金额,{order_id}充值订单,{price}充值金额', '', 1, 0),
(17, 'send_order_refund_no_status', '退款申请未通过提醒发送', '退款申请未通过给用户提醒发送', 1, 1, 1, 1, 0, 0, '退款申请拒绝通知', '您好！您的订单{order_id}已拒绝退款。', 0, 'OPENTM410119152', '1451', 0, '0', '{order_id}订单号,{store_name}商品名称,{pay_price}订单金额', '', 1, 0),
(18, 'send_order_apply_refund', '申请退款给客服发消息', '申请退款给客服发消息', 1, 1, 0, 0, 1, 1, '您有新的退款待处理', '{admin_name}管理员,您有一笔退款订单待处理，订单号{order_id}!', 0, 'OPENTM410119152', '0', 440407, '您有个订单退款请注意查收\\n订单号：{order_id}', '{admin_name}管理员,{order_id}订单号', 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=ee02a214-9e5d-4925-a4e3-c1322cb3a0a1', 2, 0),
(19, 'admin_pay_success_code', '下单给客服发消息', '下单支付给客服发消息', 1, 1, 0, 0, 1, 1, '您有新的订单待处理', '{admin_name}管理员,您有一笔支付成功的订单待处理，订单号{order_id}!', 0, 'OPENTM408237350', '0', 440405, '您有个新订单请注意查收\\n订单号：{order_id}', '{admin_name}管理员,{order_id}订单号', 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=ee02a214-9e5d-4925-a4e3-c1322cb3a0a1', 2, 0),
(20, 'order_deliver_success', '发货提醒发送', '发货用户提醒发送', 1, 1, 1, 1, 1, 0, '发货通知', '亲爱的用户{nickname}您的商品{store_name}，订单号{order_id}已发货，配送员{delivery_name}，配送员电话{delivery_id}，请注意查收', 0, 'OPENTM200565259', '1458', 441596, '0', '{nickname}用户昵称,{store_name}商品名称,{order_id}订单号,{delivery_name}配送员姓名,{delivery_id}配送员电话,{user_address}收货地址', '', 1, 0),
(21, 'order_postage_success', '发货快递提醒发送', '发货快递用户提醒发送', 1, 1, 1, 1, 1, 0, '发货通知', '亲爱的用户{nickname}您的商品{store_name}，订单号{order_id}已发货，快递公司{delivery_name}，快递单号{delivery_id},请注意查收', 0, 'OPENTM200565259', '1458', 441596, '0', '{nickname}用户昵称,{store_name}商品名称,{order_id}订单号,{delivery_name}快递名称,{delivery_id}快递单号,{user_address}收货地址', '', 1, 0),
(22, 'send_order_pink_clone', '取消拼团提醒发送', '取消拼团给用户提醒发送', 1, 1, 1, 1, 0, 0, '取消拼团通知', '亲，您的拼团取消，活动名称{pink_title}', 0, 'OPENTM401113750', '3353', 0, '0', '{pink_title}活动名称{count}拼团人数', '', 1, 0),
(23, 'can_pink_success', '参团成功提醒发送', '参团成功给用户提醒发送', 1, 1, 1, 1, 0, 0, '参团成功通知', '亲，您已成功参与拼团，活动名称{pink_title}', 0, 'OPENTM414349441', '3353', 0, '0', '{pink_title}活动名称,{nickname}团长,{count}拼团人数,{pink_time}开团时间', '', 1, 0),
(24, 'kefu_send_extract_application', '提现申请给客服发消息', '提现申请给客服发消息', 1, 0, 0, 0, 0, 1, '你有个新的提现申请待处理', '您有一笔提现申请待处理，提现金额{money}!', 0, '', '0', 0, '您有个提现申请请注意查收\\n>提现金额{money}', '{nickname}用户昵称,{money}提现金额', 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=ee02a214-9e5d-4925-a4e3-c1322cb3a0a1', 2, 0),
(25, 'send_admin_confirm_take_over', '收货给客服发消息', '收货给客服发消息', 1, 0, 0, 0, 1, 1, '你有个新的用户收货待处理', '您有一笔订单已经确认收货，订单号{order_id}!', 0, '', '0', 440408, '您有个订单确认收货\\n>订单号{order_id}', '{store_title}商品名称,{order_id}订单号', 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=ee02a214-9e5d-4925-a4e3-c1322cb3a0a1', 2, 0),
(26, 'order_pay_false', '提醒付款通知', '提醒付款通知用户提醒发送', 1, 1, 0, 0, 1, 0, '提醒付款通知', '您有未付款订单,订单号为:{order_id}，商品数量有限，请及时付款。', 0, '', '', 440409, '0', '', '', 1, 0);

-- 修改表数据
UPDATE  `eb_system_menus`  set `menu_path` = '/admin/setting/system_config_retail/2/9' where `menu_path` = '/admin/setting/system_config_retail/3/9';

-- 菜单权限数据
INSERT INTO `eb_system_menus` (`id`, `pid`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(971, 4, '', '售后退款', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/order/refund', '4', 1, '', 0, 'admin-order-refund', 0),
(972, 26, '', '分销等级', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/setting/membership_level/index', '26', 1, '', 0, '/admin/setting/membership_level/index', 0),
(973, 27, '', '充值金额配置', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/system/config/system_group/list/62', '27', 1, '', 0, '', 0),
(978, 569, '', '附件分类删除', 'admin', '', '', 'file/category/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '25/566/569', 2, '', 0, '', 0),
(980, 12, '', '消息管理', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/setting/notification/index', '12', 1, '', 0, 'setting-notification', 0),
(981, 972, '', '分销员等级列表', 'admin', '', '', 'agent/level', 'GET', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(983, 972, '', '添加分销员等级', 'admin', '', '', 'agent/level', 'POST', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(984, 972, '', '添加分销员等级表单', 'admin', '', '', 'agent/level/create', 'GET', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(987, 971, '', '售后订单列表', 'admin', '', '', 'refund/list', 'GET', '[]', 0, 0, 0, 1, '', '4/971', 2, '', 0, '', 0),
(988, 971, '', '商家同意退款，等待用户退货', 'admin', '', '', 'refund/agree/<order_id>', 'GET', '[]', 0, 0, 0, 1, '', '4/971', 2, '', 0, '', 0),
(989, 972, '', '修改分销等级状态', 'admin', '', '', 'agent/level/set_status/<id>/<status>', 'PUT', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(990, 972, '', '编辑分销员等级表单', 'admin', '', '', 'agent/level/<id>/edit', 'GET', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(991, 972, '', '编辑分销员等级', 'admin', '', '', 'agent/level/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(992, 972, '', '删除分销员等级', 'admin', '', '', 'agent/level/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(993, 972, '', '分销员等级任务列表', 'admin', '', '', 'agent/level_task', 'GET', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(994, 972, '', '添加分销员等级任务表单', 'admin', '', '', 'agent/level_task/create', 'GET', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(995, 972, '', '添加分销员等级任务', 'admin', '', '', 'agent/level_task', 'POST', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(996, 972, '', '编辑分销员等级任务表单', 'admin', '', '', 'agent/level_task/<id>/edit', 'GET', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(997, 972, '', '编辑分销员等级任务', 'admin', '', '', 'agent/level_task/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(998, 972, '', '修改分销等级任务状态', 'admin', '', '', 'agent/level_task/set_status/<id>/<status>', 'PUT', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(999, 972, '', '删除分销员等级任务', 'admin', '', '', 'agent/level_task/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '26/972', 2, '', 0, '', 0),
(1000, 29, '', '获取赠送分销等级表单', 'admin', '', '', 'agent/get_level_form', 'GET', '[]', 0, 0, 0, 1, '', '26/29', 2, '', 0, '', 0),
(1001, 29, '', '赠送分销等级', 'admin', '', '', 'agent/give_level', 'POST', '[]', 0, 0, 0, 1, '', '26/29', 2, '', 0, '', 0),
(1002, 959, '', '优惠套餐列表', 'admin', '', '', 'marketing/discounts/list', 'GET', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(1003, 959, '', '优惠套餐详情', 'admin', '', '', 'marketing/discounts/info/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(1004, 980, '', '系统通知列表', 'admin', '', '', 'setting/notification/index', 'GET', '[]', 0, 0, 0, 1, '', '12/980', 2, '', 0, '', 0),
(1005, 980, '', '获取单条通知数据', 'admin', '', '', 'setting/notification/info', 'GET', '[]', 0, 0, 0, 1, '', '12/980', 2, '', 0, '', 0),
(1006, 980, '', '保存通知设置', 'admin', '', '', 'setting/notification/save', 'POST', '[]', 0, 0, 0, 1, '', '12/980', 2, '', 0, '', 0),
(1008, 930, '', '积分商品列表', 'admin', '', '', 'marketing/integral_product', 'GET', '[]', 0, 0, 0, 1, '', '27/34/930', 2, '', 0, '', 0),
(1009, 930, '', '修改积分商品状态', 'admin', '', '', 'marketing/integral/set_show/<id>/<is_show>', 'PUT', '[]', 0, 0, 0, 1, '', '27/34/930', 2, '', 0, '', 0),
(1010, 932, '', '积分商城订单数据', 'admin', '', '', 'marketing/integral/order/chart', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932', 2, '', 0, '', 0),
(1011, 932, '', '积分兑换订单导出', 'admin', '', '', 'export/storeIntegralOrder', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932', 2, '', 0, '', 0),
(1012, 932, '', '删除积分订单', 'admin', '', '', 'marketing/integral/order/del/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '27/34/932', 2, '', 0, '', 0),
(1013, 959, '', '优惠套餐删除', 'admin', '', '', 'marketing/discounts/del/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '27/959', 2, '', 0, '', 0),
(1014, 657, '', '设置Diy默认数据', 'admin', '', '', 'diy/set_default_data/<id>', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1015, 657, '', '还原Diy默认数据', 'admin', '', '', 'diy/recovery/<id>', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1016, 657, '', '获取门店核销开启状态', 'admin', '', '', 'diy/get_store_status', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1017, 657, '', '获取所有二级分类', 'admin', '', '', 'diy/get_by_category', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1018, 657, '', '获取推荐不同类型商品', 'admin', '', '', 'diy/groom_list/<type>', 'GET', '[]', 0, 0, 0, 1, '', '12/656/657', 2, '', 0, '', 0),
(1019, 687, '', '同步主播', 'admin', '', '', 'live/anchor/syncAnchor', 'GET', '[]', 0, 0, 0, 1, '', '27/686/687', 2, '', 0, '', 0),
(1020, 145, '', '同步物流公司', 'admin', '', '', 'freight/express/sync_express', 'GET', '[]', 0, 0, 0, 1, '', '25/145', 2, '', 0, '', 0),
(1021, 585, '', '赠送付费会员时长', 'admin', '', '', 'user/give_level_time/<id>', 'GET', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1022, 585, '', '执行赠送付费会员时长', 'admin', '', '', 'user/save_give_level_time/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1023, 29, '', '推广人头部统计', 'admin', '', '', 'agent/stair/statistics', 'GET', '[]', 0, 0, 0, 1, '', '26/29', 2, '', 0, '', 0),
(1024, 29, '', '推广订单列表头部', 'admin', '', '', 'agent/stair/order/statistics', 'GET', '[]', 0, 0, 0, 1, '', '26/29', 2, '', 0, '', 0),
(1025, 584, '', '取消推广资格', 'admin', '', '', 'agent/stair/delete_system_spread/<uid>', 'PUT', '[]', 0, 0, 0, 1, '', '26/29/584', 2, '', 0, '', 0),
(1026, 585, '', '添加用户', 'admin', '', '', 'user/user/save', 'POST', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1027, 585, '', '获取用户标签', 'admin', '', '', 'user/label/<uid>', 'GET', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1028, 585, '', '设置和取消用户标签', 'admin', '', '', 'user/label/<uid>', 'POST', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1029, 585, '', '用户列表头部数据', 'admin', '', '', 'user/user/type_header', 'GET', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1030, 585, '', '修改用户状态', 'admin', '', '', 'user/set_status/<status>/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '9/10/585', 2, '', 0, '', 0),
(1031, 586, '', '用户等级详情', 'admin', '', '', 'user/user_level/read/<id>', 'GET', '[]', 0, 0, 0, 1, '', '9/11/586', 2, '', 0, '', 0),
(1032, 11, '', '用户等级列表快速编辑', 'admin', '', '', 'user/user_level/set_value/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '9/11', 2, '', 0, '', 0),
(1033, 903, '', '会员卡修改状态', 'admin', '', '', 'user/member_card/set_status', 'GET', '[]', 0, 0, 0, 1, '', '9/731/903', 2, '', 0, '', 0),
(1034, 751, '', '会员类型修改状态', 'admin', '', '', 'user/member_ship/set_ship_status', 'GET', '[]', 0, 0, 0, 1, '', '9/731/751', 2, '', 0, '', 0);

-- 修改验证码失效配置
update `eb_system_config` set `config_tab_id` =26 where `menu_name` = 'verify_expire_time';
-- 去掉待补货数量配置
DELETE FROM `eb_system_config` where `menu_name` = 'replenishment_num';