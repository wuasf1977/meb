-- 增加小程序端客服选择配合

INSERT INTO `eb_system_config` (`id`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(null, 'routine_contact_type', 'radio', NULL, 7, '1=>小程序客服\n0=>智慧客服系统', NULL, NULL, NULL, NULL, '0', '小程序客服类型', '小程序客服类型', 0, 1);


DROP TABLE IF EXISTS `eb_luck_lottery`;

CREATE TABLE `eb_luck_lottery` (
  `id` int(10) NOT NULL AUTO_INCREMENT,
  `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '抽奖类型1:九宫格2：大转盘3：九宫格升级版 4：幸运翻牌',
  `name` varchar(255) NOT NULL DEFAULT '' COMMENT '抽奖活动名称',
  `desc` varchar(255) NOT NULL DEFAULT '' COMMENT '活动描述',
  `image` varchar(255) NOT NULL DEFAULT '' COMMENT '活动背景图',
  `factor` tinyint(1) NOT NULL DEFAULT '1' COMMENT '抽奖消耗：1:积分2：余额3：下单支付成功4：关注5：订单评价',
  `factor_num` smallint(5) DEFAULT '10' COMMENT '获取一次抽奖的条件数量',
  `attends_user` tinyint(1) NOT NULL DEFAULT '1' COMMENT '参与用户1：所有2：部分',
  `user_level` text COMMENT '参与用户等级',
  `user_label` text COMMENT '参与用户标签',
  `is_svip` tinyint(1) NOT NULL DEFAULT '1' COMMENT '参与用户是否付费会员',
  `prize_num` smallint(5) NOT NULL DEFAULT '0' COMMENT '奖品数量',
  `start_time` int(11) NOT NULL DEFAULT '0' COMMENT '开始时间',
  `end_time` int(11) NOT NULL DEFAULT '0' COMMENT '结束时间',
  `lottery_num_term` tinyint(1) NOT NULL DEFAULT '1' COMMENT '抽奖次数限制：1：每天2：每人',
  `lottery_num` smallint(5) NOT NULL DEFAULT '1' COMMENT '抽奖次数',
  `spread_num` smallint(5) NOT NULL DEFAULT '1' COMMENT '关注推广获取抽奖次数',
  `is_all_record` tinyint(1) NOT NULL DEFAULT '1' COMMENT '中奖纪录展示',
  `is_personal_record` tinyint(1) NOT NULL DEFAULT '1' COMMENT '个人中奖纪录展示',
  `is_content` tinyint(1) NOT NULL DEFAULT '1' COMMENT '活动规格是否展示',
  `content` longtext COMMENT '活动文案抽奖协议之类',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
  `sort` smallint(5) NOT NULL DEFAULT '0' COMMENT '排序',
  `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
  `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/*Data for the table `eb_luck_lottery` */

/*Table structure for table `eb_luck_lottery_record` */

DROP TABLE IF EXISTS `eb_luck_lottery_record`;

CREATE TABLE `eb_luck_lottery_record` (
  `id` int(10) NOT NULL AUTO_INCREMENT,
  `uid` int(10) NOT NULL DEFAULT '0' COMMENT '用户uid',
  `lottery_id` int(10) NOT NULL DEFAULT '0' COMMENT '活动id',
  `prize_id` int(10) NOT NULL DEFAULT '0' COMMENT '奖品id',
  `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '奖品类型1：未中奖2：积分3:余额4：红包5:优惠券6：站内商品7：等级经验8：用户等级 9：svip天数',
  `is_receive` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否领取',
  `receive_time` int(11) NOT NULL DEFAULT '0' COMMENT '领取时间',
  `receive_info` text COMMENT '收获地址、备注等',
  `is_deliver` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否发货',
  `deliver_time` int(11) NOT NULL DEFAULT '0' COMMENT '发货处理时间',
  `deliver_info` text COMMENT '发货单号、备注等',
  `add_time` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `uid` (`uid`),
  KEY `prize_id` (`prize_id`),
  KEY `lottery_id` (`lottery_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8;

/*Data for the table `eb_luck_lottery_record` */

/*Table structure for table `eb_luck_prize` */

DROP TABLE IF EXISTS `eb_luck_prize`;

CREATE TABLE `eb_luck_prize` (
  `id` int(10) NOT NULL AUTO_INCREMENT COMMENT '奖品主键id',
  `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '奖品类型1：未中奖2：积分3:余额4：红包5:优惠券6：站内商品7：等级经验8：用户等级 9：svip天数',
  `lottery_id` int(10) NOT NULL DEFAULT '0' COMMENT '抽奖活动id',
  `name` varchar(255) NOT NULL DEFAULT '' COMMENT '奖品名称',
  `prompt` varchar(255) NOT NULL DEFAULT '' COMMENT '中奖提示语',
  `image` varchar(255) NOT NULL DEFAULT '' COMMENT '奖品图片',
  `chance` smallint(5) NOT NULL DEFAULT '10' COMMENT '中奖基数',
  `total` smallint(5) NOT NULL DEFAULT '1' COMMENT '奖品数量',
  `coupon_id` int(10) NOT NULL DEFAULT '0' COMMENT '关联优惠券id',
  `product_id` int(10) NOT NULL DEFAULT '0' COMMENT '关联商品id',
  `unique` varchar(20) NOT NULL DEFAULT '' COMMENT '关联商品规格唯一值',
  `num` int(8) NOT NULL DEFAULT '0' COMMENT '积分 经验 会员天数',
  `sort` smallint(5) NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
  `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
  `add_time` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `lottery_id` (`lottery_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;


--
-- 表的结构 `eb_store_integral`
--

CREATE TABLE IF NOT EXISTS `eb_store_integral` (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '积分商品ID',
  `image` varchar(256) NOT NULL DEFAULT '' COMMENT '商品图片',
  `product_id` int(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '商品id',
  `images` varchar(2000) NOT NULL DEFAULT '' COMMENT '轮播图',
  `title` varchar(255) NOT NULL DEFAULT '' COMMENT '活动标题',
  `price` int(10) NOT NULL DEFAULT '0' COMMENT '兑换积分',
  `sort` int(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '排序',
  `sales` int(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '销量',
  `unit_name` varchar(16) NOT NULL DEFAULT '' COMMENT '单位名',
  `stock` int(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '库存',
  `add_time` varchar(128) NOT NULL DEFAULT '0' COMMENT '添加时间',
  `is_host` tinyint(1) UNSIGNED NOT NULL DEFAULT '0' COMMENT '推荐',
  `is_show` tinyint(1) UNSIGNED NOT NULL DEFAULT '1' COMMENT '商品状态',
  `is_del` tinyint(1) UNSIGNED NOT NULL DEFAULT '0' COMMENT '删除',
  `num` int(11) NOT NULL DEFAULT '0' COMMENT '最多积分几个',
  `quota` int(10) NOT NULL DEFAULT '0' COMMENT '限购总数',
  `once_num` int(11) NOT NULL DEFAULT '0' COMMENT '单次购买个数',
  `quota_show` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='积分商品表';

-- --------------------------------------------------------
--
-- 表的结构 `eb_store_integral_order`
--
CREATE TABLE IF NOT EXISTS `eb_store_integral_order`  (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '订单ID',
  `order_id` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '0' COMMENT '订单号',
  `uid` int(11) UNSIGNED NOT NULL DEFAULT 0 COMMENT '用户id',
  `real_name` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '用户姓名',
  `user_phone` varchar(18) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '用户电话',
  `user_address` varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '详细地址',
  `product_id` int(11) NOT NULL DEFAULT 0 COMMENT '商品id',
  `image` varchar(256) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '商品图片',
  `store_name` varchar(128) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '商品名称',
  `suk` varchar(128) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '规格',
  `total_num` int(11) UNSIGNED NOT NULL DEFAULT 0 COMMENT '订单商品总数',
  `price` decimal(8, 2) NOT NULL DEFAULT 0.00 COMMENT '单价',
  `total_price` decimal(8, 2) UNSIGNED NOT NULL DEFAULT 0.00 COMMENT '总积分',
  `add_time` int(11) UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建时间',
  `status` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1：待发货；2：待收货；3：已完成；',
  `delivery_name` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '快递名称/送货人姓名',
  `delivery_code` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '快递公司编码',
  `delivery_type` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '发货类型',
  `delivery_id` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '快递单号/手机号',
  `fictitious_content` varchar(500) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '虚拟发货内容',
  `delivery_uid` int(11) NOT NULL DEFAULT 0 COMMENT '配送员id',
  `mark` varchar(512) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '备注',
  `is_del` tinyint(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否删除',
  `remark` varchar(512) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '管理员备注',
  `mer_id` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT '商户ID',
  `is_mer_check` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `is_remind` tinyint(1) UNSIGNED NULL DEFAULT 0 COMMENT '消息提醒',
  `is_system_del` tinyint(1) NULL DEFAULT 0 COMMENT '后台是否删除',
  `channel_type` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '用户访问端标识',
  `province` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '用户省份',
  `express_dump` varchar(502) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '订单面单打印信息',
  `verify_code` varchar(125) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '核销码',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `order_id_2`(`order_id`, `uid`) USING BTREE,
  INDEX `uid`(`uid`) USING BTREE,
  INDEX `add_time`(`add_time`) USING BTREE,
  INDEX `status`(`status`) USING BTREE,
  INDEX `is_del`(`is_del`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='积分订单表';

-- --------------------------------------------------------
--
-- 表的结构 `eb_store_integral_order_status`
--
CREATE TABLE IF NOT EXISTS `eb_store_integral_order_status`  (
  `oid` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT '订单id',
  `change_type` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '操作类型',
  `change_message` varchar(256) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '操作备注',
  `change_time` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT '操作时间',
  INDEX `oid`(`oid`) USING BTREE,
  INDEX `change_type`(`change_type`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='积分订单操作记录表';


/* 抽奖相关菜单权限 */
INSERT INTO `eb_system_menus` (`id`, `pid`, `icon`, `menu_name`, `module`, `controller`, `action`, `api_url`, `methods`, `params`, `sort`, `is_show`, `is_show_path`, `access`, `menu_path`, `path`, `auth_type`, `header`, `is_header`, `unique_auth`, `is_del`) VALUES
(919, 27, '', '九宫格抽奖', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/marketing/lottery/index', '27', 1, '', 0, 'marketing-lottery-index', 0),
(920, 919, '', '抽奖活动列表', 'admin', '', '', 'lottery/list', 'GET', '[]', 0, 0, 0, 1, '', '27/913', 2, '', 0, 'lottery-list', 0),
(921, 919, '', '抽奖详情', 'admin', '', '', 'lottery/detail/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/913', 2, '', 0, '', 0),
(922, 919, '', '创建抽奖', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, 'admin-marketing-lottery-create', '27/913', 1, '', 0, '/admin/marketing/lottery/create', 0),
(923, 919, '', '抽奖记录列表', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, 'admin-marketing-lottery-recording_list-id', '27/913', 1, '', 0, '/admin/marketing/lottery/recording_list/<id>', 0),
(924, 922, '', '添加抽奖活动', 'admin', '', '', 'lottery/add', 'POST', '[]', 0, 0, 0, 1, '', '27/913/922', 2, '', 0, '', 0),
(925, 922, '', '修改抽奖活动', 'admin', '', '', 'lottery/edit/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '27/913/922', 2, '', 0, '', 0),
(926, 919, '', '删除抽奖活动', 'admin', '', '', 'lottery/del/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '27/913', 2, '', 0, '', 0),
(927, 919, '', '设置抽奖活动是否显示', 'admin', '', '', 'lottery/set_status/<id>/<status>', 'POST', '[]', 0, 0, 0, 1, '', '27/913', 2, '', 0, '', 0),
(928, 923, '', '获取抽奖记录列表', 'admin', '', '', 'lottery/record/list/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/913/923', 2, '', 0, '', 0),
(929, 923, '', '中奖发货备注', 'admin', '', '', 'lottery/record/deliver', 'POST', '[]', 0, 0, 0, 1, '', '27/913/923', 2, '', 0, '', 0),
(930, 34, '', '积分商品', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/marketing/store_integral/index', '27/34', 1, '', 0, 'marketing-store_integral', 0),
(931, 34, '', '添加积分商品', 'admin', '', '', '', '', '[]', 0, 1, 1, 1, '/admin/marketing/store_integral/create', '27/34', 1, '', 0, 'marketing-store_integral-create', 0),
(932, 34, '', '订单管理', 'admin', '', '', '', '', '[]', 0, 1, 0, 1, '/admin/marketing/store_integral/order_list', '27/34', 1, '', 0, 'marketing-store_integral-order', 0),
(933, 34, '', '批量添加积分商品', 'admin', '', '', '', '', '[]', 0, 1, 1, 1, '/pages/marketing/store_integral/add_store_integral', '27/34', 1, '', 0, 'marketing-store_integral-create', 0),
(934, 930, '', '附加权限', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, '/admin*', '27/34/930/934', 1, '', 0, '', 0),
(935, 934, '', '积分商品批量保存', 'admin', '', '', 'marketing/integral/batch', 'POST', '[]', 0, 0, 0, 1, '', '27/34/930/934', 2, '', 0, '', 0),
(936, 934, '', '积分详情', 'admin', '', '', 'marketing/integral/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/930/934', 2, '', 0, '', 0),
(937, 934, '', '修改积分商品状态', 'admin', '', '', 'marketing/integral/set_status/<id>/<status>', 'PUT', '[]', 0, 0, 0, 1, '', '27/34/930/934/934', 2, '', 0, '', 0),
(938, 934, '', '积分商品删除', 'admin', '', '', 'marketing/integral/<id>', 'DELETE', '[]', 0, 0, 0, 1, '', '27/34/930/934/934', 2, '', 0, '', 0),
(939, 930, '', '公共权限', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, '/admin*', '27/34/930', 1, '', 0, '', 0),
(940, 939, '', '分类树型列表', 'admin', '', '', 'product/category/tree/<type>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/930/939', 2, '', 0, '', 0),
(941, 939, '', '商品插件列表', 'admin', '', '', 'product/product/list', 'GET', '[]', 0, 0, 0, 1, '', '27/34/930/939', 2, '', 0, '', 0),
(942, 939, '', '商品规格和获取', 'admin', '', '', 'product/product/attrs/<id>/<type>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/930/939', 2, '', 0, '', 0),
(943, 932, '', '积分商城订单列表', 'admin', '', '', 'marketing/integral/order/list', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932', 2, '', 0, '', 0),
(944, 932, '', '附加权限', 'admin', '', '', '', '', '[]', 0, 0, 0, 1, '/admin*', '27/34/932', 1, '', 0, '', 0),
(945, 944, '', '订单详情', 'admin', '', '', 'marketing/integral/order/info/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(946, 944, '', '备注信息', 'admin', '', '', 'marketing/integral/order/remark/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(947, 944, '', '订单状态', 'admin', '', '', 'marketing/integral/order/status/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(948, 944, '', '发送货', 'admin', '', '', 'marketing/integral/order/delivery/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(949, 944, '', '获取配送信', 'admin', '', '', 'marketing/integral/order/distribution/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(950, 944, '', '修改配送信息', 'admin', '', '', 'marketing/integral/order/distribution/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(951, 944, '', '确认收货', 'admin', '', '', 'marketing/integral/order/take/<id>', 'PUT', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(952, 944, '', '获取物流信息', 'admin', '', '', 'marketing/integral/order/express/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(953, 944, '', '打印订单', 'admin', '', '', 'marketing/integral/order/print/<id>', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(954, 944, '', '获取物流公司', 'admin', '', '', 'marketing/integral/order/express_list', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(955, 944, '', '获取配送员', 'admin', '', '', 'marketing/integral/order/delivery/list', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(956, 944, '', '电子面单模版', 'admin', '', '', 'marketing/integral/order/express/temp', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(957, 944, '', '面单默认信息', 'admin', '', '', 'marketing/integral/order/sheet_info', 'GET', '[]', 0, 0, 0, 1, '', '27/34/932/944', 2, '', 0, '', 0),
(958, 934, '', '积分商品保存', 'admin', '', '', 'marketing/integral/<id>', 'POST', '[]', 0, 0, 0, 1, '', '27/34/930/934', 2, '', 0, '', 0);

-- 增加个人中心采单
INSERT INTO `eb_system_group_data` (`id`, `gid`, `value`, `add_time`, `sort`, `status`) VALUES
(331, 54, '{\"name\":{\"type\":\"input\",\"value\":\"\\u4e2d\\u5956\\u8bb0\\u5f55\"},\"pic\":{\"type\":\"upload\",\"value\":\"https:\\/\\/pro13.liuslin.top\\/uploads\\/attach\\/2021\\/04\\/20210412\\/5f3423bdca83b3c988afd15000d3b1ce.png\"},\"url\":{\"type\":\"select\",\"value\":\"\\/pages\\/activity\\/lottery\\/grids\\/record\"}}', 1617789500, 1, 1),
(332, 54, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u5151\\u6362\"},\"pic\":{\"type\":\"upload\",\"value\":\"https:\\/\\/pro13.liuslin.top\\/uploads\\/attach\\/2021\\/04\\/20210412\\/a377176f6808c45ee34270377c32ffb3.png\"},\"url\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/exchange_record\"}}', 1618200473, 1, 1);


-- 增加推广抽奖次数
ALTER TABLE `eb_user`  ADD `spread_lottery` int(10) NOT NULL DEFAULT '1' COMMENT '推广获取抽奖次数'  AFTER `spread_time`;

-- 增加积分商城数据配置
INSERT INTO `eb_system_group` (`id`, `cate_id`, `name`, `info`, `config_name`, `fields`) VALUES
(68, 1, '积分商城轮播图', '积分商城轮播图', 'integral_shop_banner', '[{\"name\":\"\\u56fe\\u7247\",\"title\":\"img\",\"type\":\"upload\",\"param\":\"\"},{\"name\":\"\\u63cf\\u8ff0\",\"title\":\"comment\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u8df3\\u8f6c\\u94fe\\u63a5\",\"title\":\"link\",\"type\":\"input\",\"param\":\"\"}]');

-- 增加前端页面链接组合数据
INSERT INTO `eb_system_group` (`id`, `cate_id`, `name`, `info`, `config_name`, `fields`) VALUES
(69, 1, '前端页面链接', '前端页面链接', 'uni_app_link', '[{\"name\":\"\\u540d\\u79f0\",\"title\":\"name\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u5730\\u5740\",\"title\":\"link\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u53c2\\u6570\",\"title\":\"param\",\"type\":\"input\",\"param\":\"\"},{\"name\":\"\\u4e8b\\u4f8b\",\"title\":\"example\",\"type\":\"input\",\"param\":\"\"}]');

INSERT INTO `eb_system_group_data` (`id`, `gid`, `value`, `add_time`, `sort`, `status`) VALUES
(334, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5546\\u57ce\\u9996\\u9875\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/index\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/index\\/index\"}}', 1618044532, 1, 1),
(335, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5546\\u57ce\\u5206\\u7c7b\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/goods_cate\\/goods_cate\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/goods_cate\\/goods_cate\"}}', 1618044607, 1, 1),
(336, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u8d2d\\u7269\\u8f66\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/order_addcart\\/order_addcart\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/order_addcart\\/order_addcart\"}}', 1618044648, 1, 1),
(337, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u4e2a\\u4eba\\u4e2d\\u5fc3\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/user\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/user\\/index\"}}', 1618044692, 1, 1),
(338, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5206\\u7c7b\\u5546\\u54c1\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/goods_list\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"sid=1&title=\\u6d4b\\u8bd5\\u5206\\u7c7b\\u540d\\u79f0\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/goods_list\\/index?sid=1&title=\\u6d4b\\u8bd5\\u5206\\u7c7b\\u540d\\u79f0\"}}', 1618044726, 1, 1),
(339, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5546\\u54c1\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/goods_details\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"id=\\u5546\\u54c1ID\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/goods_details\\/index?id=1\"}}', 1618044748, 1, 1),
(340, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6587\\u7ae0\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/news_list\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"id=\\u6587\\u7ae0ID\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/news_details\\/index?id=1\"}}', 1618044771, 1, 1),
(341, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u4f18\\u60e0\\u5238\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_get_coupon\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_get_coupon\\/index\"}}', 1618044788, 1, 1),
(342, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u8d85\\u503c\\u7206\\u6b3e\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/columnGoods\\/HotNewGoods\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"type=\\u7c7b\\u578bID\\uff0c1=\\u7cbe\\u54c1\\u63a8\\u8350\\uff0c2=\\u70ed\\u95e8\\u699c\\u5355\\uff0c3=\\u9996\\u53d1\\u65b0\\u54c1\\uff0c4=\\u4fc3\\u9500\\u5355\\u54c1\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/columnGoods\\/HotNewGoods\\/index?type=1\"}}', 1618044807, 1, 1),
(343, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u7b7e\\u5230\\u9875\\u9762\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_sgin\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_sgin\\/index\"}}', 1618044822, 1, 1),
(344, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6536\\u85cf\\u9875\\u9762\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_goods_collection\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_goods_collection\\/index\"}}', 1618044848, 1, 1),
(345, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u62fc\\u56e2\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_combination\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_combination\\/index\"}}', 1618044886, 1, 1),
(346, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u62fc\\u56e2\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_combination_details\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"id=\\u62fc\\u56e2ID\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_combination_details\\/index?id=1\"}}', 1618044903, 1, 1),
(347, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79d2\\u6740\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_seckill\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_seckill\\/index\"}}', 1618045199, 1, 1),
(348, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79d2\\u6740\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_seckill_details\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"id=\\u79d2\\u6740ID&time=\\u8be5\\u79d2\\u6740\\u5546\\u54c1\\u4eca\\u5929\\u7ed3\\u675f\\u65f6\\u95f4\\u6233&status=\\u5f00\\u542f\\u79d2\\u6740\\u72b6\\u6001\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_seckill_details\\/index?id=1&time=1595239200&status=1\"}}', 1618045221, 1, 1),
(349, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u780d\\u4ef7\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_bargain\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_bargain\\/index\"}}', 1618045233, 1, 1),
(350, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u780d\\u4ef7\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_bargain_details\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"id=\\u780d\\u4ef7\\u5546\\u54c1ID&bargain=\\u780d\\u4ef7ID\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/goods_bargain_details\\/index?id=1&bargain=1\"}}', 1618045262, 1, 1),
(351, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5730\\u5740\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_address_list\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_address_list\\/index\"}}', 1618045294, 1, 1),
(352, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6211\\u7684\\u8d26\\u6237\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_info\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_info\\/index\"}}', 1618045308, 1, 1),
(353, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u4e2a\\u4eba\\u8d44\\u6599\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_info\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_info\\/index\"}}', 1618045580, 1, 1),
(354, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_integral\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_integral\\/index\"}}', 1618045591, 1, 1),
(355, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6211\\u7684\\u8ba2\\u5355\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/order_list\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/order_list\\/index\"}}', 1618045605, 1, 1),
(356, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6211\\u7684\\u4f18\\u60e0\\u5238\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_coupon\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_coupon\\/index\"}}', 1618045615, 1, 1),
(357, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u8ba2\\u5355\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/order_details\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"order_id=\\u8ba2\\u5355\\u53f7\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/order_details\\/index?order_id=wx88888888888888888\"}}', 1618045634, 1, 1),
(358, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u9000\\u6b3e\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_return_list\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_return_list\\/index\"}}', 1618045644, 1, 1),
(359, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u7528\\u6237\\u7b49\\u7ea7\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_vip\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_vip\\/index\"}}', 1618045654, 1, 1),
(360, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u780d\\u4ef7\\u8bb0\\u5f55\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/bargain\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/bargain\\/index\"}}', 1618045665, 1, 1),
(361, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6211\\u7684\\u63a8\\u5e7f\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_spread_user\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_spread_user\\/index\"}}', 1618045676, 1, 1),
(362, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u63d0\\u73b0\\u9875\\u9762\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_cash\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_cash\\/index\"}}', 1618045687, 1, 1),
(363, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5206\\u9500\\u6d77\\u62a5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_spread_code\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_spread_code\\/index\"}}', 1618045698, 1, 1),
(364, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u63a8\\u5e7f\\u4eba\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/promoter-list\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/promoter-list\\/index\"}}', 1618045708, 1, 1),
(365, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u63d0\\u73b0\\u8bb0\\u5f55\\uff0c\\u5206\\u4f63\\u8bb0\\u5f55\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_spread_money\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"type=1=\\u63d0\\u73b0\\u8bb0\\u5f55\\uff0c2=\\u5206\\u4f63\\u8bb0\\u5f55\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_spread_money\\/index?type=1\"}}', 1618045729, 1, 1),
(366, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u63a8\\u5e7f\\u4eba\\u8ba2\\u5355\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/promoter-order\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/promoter-order\\/index\"}}', 1618045745, 1, 1),
(367, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u63a8\\u5e7f\\u4eba\\u6392\\u884c\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/promoter_rank\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/promoter_rank\\/index\"}}', 1618045757, 1, 1),
(368, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u4f63\\u91d1\\u6392\\u884c\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/commission_rank\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/commission_rank\\/index\"}}', 1618045770, 1, 1),
(369, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u8054\\u7cfb\\u5ba2\\u670d\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/customer_list\\/chat\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/customer_list\\/chat\"}}', 1618045780, 1, 1),
(370, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u7edf\\u8ba1\\u7ba1\\u7406\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/order\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/order\\/index\"}}', 1618045789, 1, 1),
(371, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u8ba2\\u5355\\u6838\\u9500\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/order_cancellation\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/order_cancellation\\/index\"}}', 1618045803, 1, 1),
(372, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u5145\\u503c\\u9875\\u9762\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_payment\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/users\\/user_payment\\/index\"}}', 1618045814, 1, 1),
(373, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u6536\\u94f6\\u9875\\u9762\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/annex\\/offline_pay\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/annex\\/offline_pay\\/index\"}}', 1618045826, 1, 1),
(374, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u4ed8\\u8d39\\u4f1a\\u5458\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/annex\\/vip_paid\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/annex\\/vip_paid\\/index\"}}', 1618045836, 1, 1),
(375, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u5546\\u57ce\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/index\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/index\"}}', 1618045896, 1, 1),
(376, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u62bd\\u5956\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/lottery\\/grids\\/index\"},\"param\":{\"type\":\"input\",\"value\":\"type=1 \\u79ef\\u5206\\u62bd\\u5956 type=5\\u63a8\\u5e7f\\u62bd\\u5956\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/lottery\\/grids\\/index?type=1\"}}', 1618045963, 1, 1),
(377, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u5151\\u6362\\u8bb0\\u5f55\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/exchange_record\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/exchange_record\"}}', 1618045993, 1, 1),
(378, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u5151\\u6362\\u8bb0\\u5f55\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/integral_order_details\"},\"param\":{\"type\":\"input\",\"value\":\"order_id=\\u8ba2\\u5355\\u53f7\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/integral_order_details?order_id=wx111499697771773952\"}}', 1618046034, 1, 1),
(379, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u5151\\u6362\\u5546\\u54c1\\u5217\\u8868\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/integral_goods_list\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/integral_goods_list\"}}', 1618046098, 1, 1),
(380, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u79ef\\u5206\\u5151\\u6362\\u5546\\u54c1\\u8be6\\u60c5\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/integral_goods_details\"},\"param\":{\"type\":\"input\",\"value\":\"id=\\u79ef\\u5206\\u5546\\u54c1id\"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/points_mall\\/integral_goods_details?id=60\"}}', 1618046132, 1, 1),
(381, 69, '{\"name\":{\"type\":\"input\",\"value\":\"\\u62bd\\u5956\\u4e2d\\u5956\\u8bb0\\u5f55\"},\"link\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/lottery\\/grids\\/record\"},\"param\":{\"type\":\"input\",\"value\":\" \"},\"example\":{\"type\":\"input\",\"value\":\"\\/pages\\/activity\\/lottery\\/grids\\/record\"}}', 1618046421, 1, 1);
