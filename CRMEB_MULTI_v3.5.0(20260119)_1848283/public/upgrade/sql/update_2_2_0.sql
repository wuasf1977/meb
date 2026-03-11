--
-- 表的结构 `eb_store_product_label`
--

CREATE TABLE IF NOT EXISTS `eb_store_product_label` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店',
    `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店ID',
    `label_cate` int(10) NOT NULL DEFAULT '0' COMMENT '标签分类',
    `label_name` varchar(255) NOT NULL DEFAULT '' COMMENT '标签名称',
    `sort` int(10) NOT NULL DEFAULT '0' COMMENT '排序',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`),
    KEY `label_cate` (`label_cate`),
    KEY `type` (`type`)
    ) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='商品标签表';

--
-- 转存表中的数据 `eb_store_product_label`
--

INSERT INTO `eb_store_product_label` (`id`, `type`, `store_id`, `label_cate`, `label_name`, `sort`, `add_time`) VALUES
(1, 1, 0, 1, '热卖单品', 0, 1650284912),
(2, 1, 0, 1, '促销单品', 0, 1650284912),
(3, 1, 0, 1, '精品推荐', 0, 1650284912),
(4, 1, 0, 1, '首发新品', 0, 1650284912),
(5, 1, 0, 1, '优品推荐', 0, 1650284912);

--
-- 表的结构 `eb_store_product_ensure`
--

CREATE TABLE IF NOT EXISTS `eb_store_product_ensure` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店',
    `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店ID',
    `name` varchar(255) NOT NULL DEFAULT '' COMMENT '标签名称',
    `image` varchar(255) NOT NULL DEFAULT '' COMMENT '图片',
    `desc` varchar(255) NOT NULL DEFAULT '' COMMENT '描述',
    `sort` int(10) NOT NULL DEFAULT '0' COMMENT '排序',
    `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`),
    KEY `store_id` (`store_id`),
    KEY `type` (`type`)
    ) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='商品保障服务表';


--
-- 表的结构 `eb_store_product_specs`
--

CREATE TABLE IF NOT EXISTS `eb_store_product_specs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `type` TINYINT(1) NULL DEFAULT '1' COMMENT '类型：1平台2:门店',
    `store_id` INT(11) NOT NULL DEFAULT '0' COMMENT '门店ID',
    `temp_id` INT(11) NOT NULL DEFAULT '0' COMMENT '模版ID',
    `name` varchar(255) NOT NULL DEFAULT '' COMMENT '参数名称',
    `value` varchar(255) NOT NULL DEFAULT '' COMMENT '参数值',
    `sort` int(10) NOT NULL DEFAULT '0' COMMENT '排序',
    `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`),
    KEY `store_id` (`store_id`),
    KEY `type` (`type`)
    ) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='商品参数表';

--
-- 转存表中的数据 `eb_store_product_ensure`
--

INSERT INTO `eb_store_product_ensure` (`id`, `type`, `store_id`, `name`, `image`, `desc`, `sort`, `status`, `add_time`) VALUES
(1, 1, 0, '特权保证', 'https://wuht.oss-cn-beijing.aliyuncs.com/attach/2022/02/69db12022022311555243.png', '特权保证', 0, 1, 1648467987),
(2, 1, 0, '店铺发货&售后', 'https://wuht.oss-cn-beijing.aliyuncs.com/attach/2022/02/69db12022022311555243.png', '店铺发货&售后', 0, 1, 1648468137),
(3, 1, 0, '退换货运费险', 'https://wuht.oss-cn-beijing.aliyuncs.com/attach/2022/02/69db12022022311555243.png', '退换货运费险', 0, 1, 1648468153),
(4, 1, 0, '7天无理由退货', 'https://wuht.oss-cn-beijing.aliyuncs.com/attach/2022/02/69db12022022311555243.png', '7天无理由退货', 0, 1, 1650284743);

-- 用户注销
ALTER TABLE `eb_user` ADD `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' AFTER `street`;
ALTER TABLE `eb_user` ADD `delete_time` TIMESTAMP NULL DEFAULT NULL COMMENT '删除时间';
ALTER TABLE `eb_user` ADD `login_city` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '登录城市' AFTER `login_type`;

ALTER TABLE `eb_user` ADD `work_uid` int(11) NOT NULL DEFAULT '0' COMMENT '绑定企业微信成员uid' AFTER `spread_lottery`;
ALTER TABLE `eb_user` ADD `work_userid` VARCHAR(64) NULL DEFAULT NULL COMMENT '绑定企业微信成员uid' AFTER `work_uid`;
-- 增加索引
ALTER TABLE `eb_user` ADD INDEX(`work_uid`);

ALTER TABLE `eb_wechat_user` ADD `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' AFTER `is_complete`;
ALTER TABLE `eb_store_service` ADD `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' AFTER `uniqid`;

-- 商品标签、保障服务、参数
ALTER TABLE `eb_store_product` ADD `store_label_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品标签iDS' AFTER `is_support_refund`;
ALTER TABLE `eb_store_product` ADD `ensure_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品保障服务ids' AFTER `store_label_id`;
ALTER TABLE `eb_store_product` ADD `specs` LONGTEXT NULL DEFAULT NULL COMMENT '商品参数' AFTER `ensure_id`;
ALTER TABLE `eb_store_product` ADD `specs_id` int(11) NOT NULL DEFAULT '0' COMMENT '参数模版ID' AFTER `specs`;

-- 秒杀商品标签、保障服务、参数
ALTER TABLE `eb_store_seckill` ADD `store_label_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品标签iDS';
ALTER TABLE `eb_store_seckill` ADD `ensure_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品保障服务ids' AFTER `store_label_id`;
ALTER TABLE `eb_store_seckill` ADD `specs` LONGTEXT NULL DEFAULT NULL COMMENT '商品参数' AFTER `ensure_id`;

-- 拼团商品标签、保障服务、参数
ALTER TABLE `eb_store_combination` ADD `store_label_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品标签iDS';
ALTER TABLE `eb_store_combination` ADD `ensure_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品保障服务ids' AFTER `store_label_id`;
ALTER TABLE `eb_store_combination` ADD `specs` LONGTEXT NULL DEFAULT NULL COMMENT '商品参数' AFTER `ensure_id`;

-- 砍价商品标签、保障服务、参数
ALTER TABLE `eb_store_bargain` ADD `store_label_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品标签iDS';
ALTER TABLE `eb_store_bargain` ADD `ensure_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品保障服务ids' AFTER `store_label_id`;
ALTER TABLE `eb_store_bargain` ADD `specs` LONGTEXT NULL DEFAULT NULL COMMENT '商品参数' AFTER `ensure_id`;

-- 积分商品标签、保障服务、参数
ALTER TABLE `eb_store_integral` ADD `store_label_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品标签iDS';
ALTER TABLE `eb_store_integral` ADD `ensure_id` LONGTEXT NULL DEFAULT NULL COMMENT '商品保障服务ids' AFTER `store_label_id`;
ALTER TABLE `eb_store_integral` ADD `specs` LONGTEXT NULL DEFAULT NULL COMMENT '商品参数' AFTER `ensure_id`;

-- 增加主键索引
ALTER TABLE `eb_store_product_attr_result` ADD `id` INT(10) NOT NULL AUTO_INCREMENT FIRST, ADD PRIMARY KEY (`id`);

-- 评论表
ALTER TABLE `eb_store_product_reply` ADD `praise` int(11) NOT NULL DEFAULT '0' COMMENT '点赞' AFTER `add_time`;
ALTER TABLE `eb_store_product_reply` ADD `views_num` int(11) NOT NULL DEFAULT '0' COMMENT '浏览量' AFTER `praise`;
-- 商品评价回复表
CREATE TABLE IF NOT EXISTS `eb_store_product_reply_comment` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `uid` int(11) NOT NULL DEFAULT '0',
  `praise` int(11) NOT NULL DEFAULT '0' COMMENT '点赞数量',
  `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
  `content` varchar(1000) NOT NULL DEFAULT '' COMMENT '回复内容',
  `pid` int(11) NOT NULL DEFAULT '0' COMMENT '上级回复id',
  `reply_id` int(11) NOT NULL DEFAULT '0' COMMENT '评论id',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `reply_id` (`reply_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='商品评价回复表';

CREATE TABLE IF NOT EXISTS `eb_store_product_label_auxiliary` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `label_id` int(11) NOT NULL DEFAULT '0',
  `product_id` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `label_id` (`label_id`,`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='商品标签辅助表';

ALTER TABLE `eb_store_product_relation` CHANGE `product_id` `relation_id` INT(10) UNSIGNED NOT NULL DEFAULT '0' COMMENT '关联ID';
-- 管理员增加电话字段
ALTER TABLE `eb_system_admin` ADD `phone` VARCHAR(32) NOT NULL DEFAULT '' COMMENT '用户电话' AFTER `real_name`;

-- 优惠券
ALTER TABLE `eb_store_coupon_issue` CHANGE `type` `type` TINYINT(2) NOT NULL DEFAULT '0' COMMENT '优惠券类型 0-通用 1-品类券 2-商品券' AFTER `cid`;
ALTER TABLE `eb_store_coupon_issue` CHANGE `receive_type` `receive_type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '1 手动领取，2 新人券，3赠送券，4会员券' AFTER `type`;
ALTER TABLE `eb_store_coupon_issue` ADD `coupon_type`  TINYINT(1) NOT NULL DEFAULT '1' COMMENT '1:满减券2:折扣券' AFTER `receive_type`;

-- 优惠活动
CREATE TABLE IF NOT EXISTS `eb_store_promotions` (
    `id` INT(10) NOT NULL AUTO_INCREMENT ,
    `pid` INT(10)  NOT NULL DEFAULT '0' COMMENT '同一活动ID' ,
    `type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '类型：1平台2:门店' ,
    `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID' ,
    `promotions_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '活动类型：1：限时折扣2:第N件N折3:满减满折4:满送' ,
    `promotions_cate` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '优惠方式1:阶梯2:循环',
    `name` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '活动名称' ,
    `title` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '优惠标题' ,
    `desc` TEXT NULL DEFAULT NULL COMMENT '优惠内容详情' ,
    `threshold_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '门槛类型1:满N元2:满N件' ,
    `threshold` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '优惠门槛' ,
    `discount_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '优惠类型1:满减2:满折' ,
    `n_piece_n_discount` TINYINT(1) NOT NULL DEFAULT '1' COMMENT 'n件n折类型：1:第二件半件2:买1送1 3:自定义' ,
    `discount` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '优惠' ,
    `give_integral` INT(10) NOT NULL DEFAULT '0' COMMENT '赠送积分' ,
    `give_coupon_id` LONGTEXT  NULL DEFAULT NULL COMMENT '赠送优惠券ID' ,
    `give_product_id` LONGTEXT  NULL DEFAULT NULL COMMENT '赠送商品ID' ,
    `give_product_unique` varchar(20) NOT NULL DEFAULT '' COMMENT '赠送商品规格唯一值',
    `overlay` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '优惠叠加' ,
    `label_id` LONGTEXT NULL DEFAULT NULL COMMENT '关联标签ids' ,
    `product_partake_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '参与商品类型：1:全部商品2：指定商品参与3：指定商品不参与' ,
    `product_id` LONGTEXT NULL DEFAULT NULL COMMENT '关联商品ids' ,
    `is_limit` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否限量0不限量1限量',
    `limit_num` int(10) NOT NULL DEFAULT '0' COMMENT '限量个数',
    `start_time` INT(10) NOT NULL DEFAULT '0' COMMENT '活动开始时间' ,
    `stop_time` INT(10) NOT NULL DEFAULT '0' COMMENT '活动结束时间' ,
    `sort` SMALLINT(5) NOT NULL DEFAULT '0' COMMENT '排序' ,
    `status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '状态' ,
    `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' ,
    `update_time` INT(10) NOT NULL DEFAULT '0' COMMENT '最后一次修改时间' ,
    `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '添加时间' ,
    PRIMARY KEY (`id`),
    KEY `pid` (`pid`),
    KEY `type` (`type`,`store_id`),
    KEY `promotions_type` (`promotions_type`),
    KEY `update_time` (`update_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8 COMMENT='优惠活动表';

CREATE TABLE IF NOT EXISTS `eb_store_promotions_auxiliary` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '类型1：关联商品2：赠送优惠券3：赠送商品' ,
    `promotions_id` int(11) NOT NULL DEFAULT '0',
    `product_partake_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '参与商品类型：1:全部商品2：指定商品参与3：指定商品不参与' ,
    `product_id` int(11) NOT NULL DEFAULT '0' COMMENT '商品id' ,
    `coupon_id` int(11) NOT NULL DEFAULT '0' COMMENT '优惠券id' ,
    `limit_num` int(10) NOT NULL DEFAULT '0' COMMENT '限量个数',
    `surplus_num` int(10) NOT NULL DEFAULT '0' COMMENT '限量剩余个数',
    `is_all` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '是否是全部规格：1是0否' ,
    `unique` LONGTEXT NULL DEFAULT NULL COMMENT '商品unique' ,
    PRIMARY KEY (`id`),
    KEY `promotions_id` (`type`,`promotions_id`,`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='优惠活动辅助表';

CREATE TABLE IF NOT EXISTS `eb_store_order_promotions` (
  `id` INT(10) NOT NULL AUTO_INCREMENT ,
  `oid` INT(10) NOT NULL DEFAULT '0' COMMENT '订单ID' ,
  `uid` INT(10) NOT NULL DEFAULT '0' COMMENT '用户uid' ,
  `promotions_id` INT(10) NOT NULL DEFAULT '0' COMMENT '优惠活动ID' ,
  `product_id` INT(10) NOT NULL DEFAULT '0' COMMENT '商品ID' ,
  `promotions_price` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '优惠金额' ,
  `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '添加时间' ,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB COMMENT = '订单优惠活动辅助表';


ALTER TABLE `eb_user_extract` ADD `extract_fee` decimal(12,2) unsigned NOT NULL DEFAULT '0.00' COMMENT '手续费金额' AFTER `extract_price`;

ALTER TABLE `eb_user_label` ADD `tag_id` VARCHAR(64) NOT NULL DEFAULT '' COMMENT '企业微信同步标签id' AFTER `label_name`;

-- 订单商品表
ALTER TABLE `eb_store_order_cart_info` ADD `uid` INT(10) NOT NULL DEFAULT '0' COMMENT '用户uid' AFTER `id`;
ALTER TABLE `eb_store_order_cart_info` ADD `promotions_id` LONGTEXT NULL DEFAULT NULL COMMENT '关联使用优惠活动ID' AFTER `product_type`;
ALTER TABLE `eb_store_order_cart_info` ADD `is_gift` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否是赠品1:是0:否' AFTER `promotions_id`;

-- 订单表
ALTER TABLE `eb_store_order` ADD `promotions_price` DECIMAL(8,2) NOT NULL DEFAULT '0.00' COMMENT '优惠活动优惠金额' AFTER `coupon_price`;
ALTER TABLE `eb_store_order` ADD `promotions_give` LONGTEXT NULL DEFAULT NULL COMMENT '优惠活动赠送' AFTER `custom_form`;
ALTER TABLE `eb_store_order` ADD `give_integral` int(10) NOT NULL DEFAULT '0' COMMENT '优惠活动赠送积分' AFTER `promotions_give`;
ALTER TABLE `eb_store_order` ADD `give_coupon` LONGTEXT NULL DEFAULT NULL COMMENT '优惠活动赠送优惠券' AFTER `give_integral`;

--
-- 表的结构 `eb_capital_flow`
--

CREATE TABLE IF NOT EXISTS `eb_capital_flow` (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '编号',
  `flow_id` varchar(32) NOT NULL DEFAULT '' COMMENT '流水id',
  `order_id` varchar(50) NOT NULL DEFAULT '' COMMENT '关联id',
  `store_id` int(11) NOT NULL DEFAULT '0' COMMENT '门店id',
  `uid` int(11) NOT NULL DEFAULT '0' COMMENT '用户id',
  `nickname` varchar(255) NOT NULL DEFAULT '' COMMENT '昵称',
  `phone` varchar(20) NOT NULL DEFAULT '' COMMENT '电话',
  `price` decimal(8,2) NOT NULL DEFAULT '0.00' COMMENT '交易金额',
  `trading_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '交易类型',
  `pay_type` varchar(32) NOT NULL DEFAULT '' COMMENT '支付类型',
  `mark` varchar(500) NOT NULL DEFAULT '' COMMENT '备注',
  `add_time` int(11) NOT NULL DEFAULT '0' COMMENT '交易时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='资金流水表';


CREATE TABLE `eb_work_channel_code` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '类型：0=全天在线；1=自动上下线',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '二维码名称',
  `cate_id` int(11) NOT NULL DEFAULT '0' COMMENT '分类',
  `label_id` varchar(1000) NOT NULL DEFAULT '' COMMENT '客户标签',
  `reserve_userid` varchar(64) NOT NULL DEFAULT '' COMMENT '备用成员',
  `userids` varchar(1000) NOT NULL DEFAULT '' COMMENT '全天在线成员',
  `skip_verify` tinyint(1) NOT NULL DEFAULT '0' COMMENT '自动加好友：0=关闭，1=开启',
  `add_upper_limit` tinyint(1) NOT NULL DEFAULT '0' COMMENT '员工添加上限0=关闭,1=开启',
  `welcome_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=使用渠道欢迎，1=默认欢迎语',
  `welcome_words` varchar(1000) NOT NULL DEFAULT '' COMMENT '欢迎语',
  `qrcode_url` varchar(255) NOT NULL DEFAULT '' COMMENT '联系我二维码链接',
  `config_id` varchar(64) NOT NULL DEFAULT '' COMMENT '新增联系方式的配置id',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态：1=开启，0=关闭',
  `client_num` int(11) NOT NULL DEFAULT '0' COMMENT '扫码添加客户人数',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  `delete_time` int(11) DEFAULT NULL COMMENT '删除时间',
  PRIMARY KEY (`id`),
  KEY `cate_id` (`cate_id`),
  KEY `status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业渠道码（联系我）';

#
# Structure for table "eb_work_channel_cycle"
#

CREATE TABLE `eb_work_channel_cycle` (
  `channel_id` int(11) NOT NULL DEFAULT '0' COMMENT '渠道码',
  `userids` varchar(1000) NOT NULL DEFAULT '' COMMENT '成员userid',
  `start_time` varchar(5) NOT NULL DEFAULT '' COMMENT '上班开始',
  `end_time` varchar(5) NOT NULL DEFAULT '' COMMENT '上班结束',
  `wokr_time` varchar(50) NOT NULL DEFAULT '' COMMENT '工作周期，json转换',
  KEY `channel_id` (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='渠道码周期规则';

#
# Structure for table "eb_work_channel_limit"
#

CREATE TABLE `eb_work_channel_limit` (
  `channel_id` int(11) NOT NULL DEFAULT '0' COMMENT '渠道码id',
  `userid` varchar(64) NOT NULL DEFAULT '' COMMENT '成员userid',
  `max` int(11) NOT NULL DEFAULT '0' COMMENT '限制个数',
  KEY `channel_id` (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='渠道码添加成员限制器';

#
# Structure for table "eb_work_client"
#

CREATE TABLE `eb_work_client` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `corp_id` varchar(18) NOT NULL DEFAULT '' COMMENT '企业微信id',
  `external_userid` varchar(64) NOT NULL COMMENT '外部联系人的userid',
  `uid` int(11) NOT NULL DEFAULT '0' COMMENT '商城用户uid',
  `name` varchar(50) CHARACTER SET utf8mb4 NOT NULL DEFAULT '' COMMENT '外部联系人的名称',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '外部联系人头像',
  `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1表示该外部联系人是微信用户，2表示该外部联系人是企业微信用户',
  `gender` tinyint(1) NOT NULL DEFAULT '0' COMMENT '性别 0-未知 1-男性 2-女性',
  `unionid` varchar(64) NOT NULL DEFAULT '' COMMENT '开放平台的唯一身份标识',
  `position` varchar(50) NOT NULL DEFAULT '' COMMENT '外部联系人的职位',
  `corp_name` varchar(50) NOT NULL DEFAULT '' COMMENT '外部联系人所在企业的简称',
  `corp_full_name` varchar(100) DEFAULT NULL COMMENT '外部联系人所在企业的主体名称',
  `external_profile` varchar(1000) DEFAULT NULL,
  `remark` varchar(255) DEFAULT NULL COMMENT '备注信息',
  `create_time` int(11) NOT NULL DEFAULT '0',
  `update_time` int(11) NOT NULL DEFAULT '0',
  `delete_time` int(11) DEFAULT NULL COMMENT '删除时间戳',
  PRIMARY KEY (`id`),
  KEY `external_userid` (`external_userid`),
  KEY `corp_id` (`corp_id`,`external_userid`),
  KEY `uid` (`uid`),
  KEY `unionid` (`unionid`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信客户';

#
# Structure for table "eb_work_client_follow"
#

CREATE TABLE `eb_work_client_follow` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `client_id` int(11) NOT NULL DEFAULT '0' COMMENT '客户id',
  `userid` varchar(64) NOT NULL DEFAULT '' COMMENT '添加了此外部联系人的企业成员userid',
  `remark` varchar(50) NOT NULL DEFAULT '' COMMENT '该成员对此外部联系人的备注',
  `description` varchar(255) NOT NULL DEFAULT '' COMMENT '该成员对此外部联系人的描述',
  `createtime` int(11) NOT NULL DEFAULT '0' COMMENT '该成员添加此外部联系人的时间',
  `remark_corp_name` varchar(50) DEFAULT NULL COMMENT '该成员对此微信客户备注的企业名称',
  `remark_mobiles` varchar(255) NOT NULL DEFAULT '' COMMENT '该成员对此客户备注的手机号码',
  `add_way` int(3) NOT NULL DEFAULT '0' COMMENT '该成员添加此客户的来源',
  `oper_userid` varchar(64) NOT NULL COMMENT '发起添加的userid，如果成员主动添加，为成员的userid；如果是客户主动添加，则为客户的外部联系人userid；如果是内部成员共享/管理员分配，则为对应的成员/管理员userid',
  `state` varchar(30) NOT NULL DEFAULT '' COMMENT '自定义字段返回数据',
  `is_del_user` tinyint(1) NOT NULL DEFAULT '0' COMMENT '客户是否删除跟踪人:0=没有,1=删除',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `state` (`state`),
  KEY `client_id` (`client_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信客服跟踪';

#
# Structure for table "eb_work_client_follow_tags"
#

CREATE TABLE `eb_work_client_follow_tags` (
  `follow_id` int(11) NOT NULL DEFAULT '0' COMMENT '跟踪人id',
  `group_name` varchar(255) NOT NULL DEFAULT '' COMMENT '该成员添加此外部联系人所打标签的分组名称',
  `tag_name` varchar(255) NOT NULL DEFAULT '' COMMENT '该成员添加此外部联系人所打标签名称',
  `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1-企业设置，2-用户自定义，3-规则组标签',
  `tag_id` varchar(32) NOT NULL DEFAULT '' COMMENT '该成员添加此外部联系人所打企业标签的id，用户自定义类型标签（type=2）不返回',
  `create_time` int(11) NOT NULL,
  KEY `follow_id` (`follow_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='企业微信客户跟踪标签';

#
# Structure for table "eb_work_department"
#

CREATE TABLE `eb_work_department` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `corp_id` varchar(18) NOT NULL DEFAULT '' COMMENT '企业id',
  `department_id` int(11) DEFAULT '0' COMMENT '部门id',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '部门名称',
  `name_en` varchar(50) NOT NULL DEFAULT '' COMMENT '部门英文名称',
  `department_leader` varchar(1000) NOT NULL DEFAULT '' COMMENT 'leader',
  `parentid` int(11) NOT NULL DEFAULT '0' COMMENT '上级id',
  `srot` int(11) NOT NULL DEFAULT '0' COMMENT '排序',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信部门';

#
# Structure for table "eb_work_group_chat"
#

CREATE TABLE `eb_work_group_chat` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `corp_id` varchar(18) NOT NULL DEFAULT '' COMMENT '企业ID',
  `chat_id` varchar(40) NOT NULL DEFAULT '' COMMENT '客户群ID',
  `name` varchar(255) NOT NULL COMMENT '群名',
  `owner` varchar(64) NOT NULL DEFAULT '' COMMENT '群主ID',
  `group_create_time` int(11) NOT NULL DEFAULT '0' COMMENT '群的创建时间',
  `notice` varchar(255) NOT NULL COMMENT '群公告',
  `admin_list` varchar(1000) NOT NULL DEFAULT '' COMMENT '群管理员userid',
  `member_num` int(11) NOT NULL DEFAULT '0' COMMENT '群人数',
  `retreat_group_num` int(11) NOT NULL DEFAULT '0' COMMENT '退群总数',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '客户群跟进状态。\r\n0 - 跟进人正常\r\n1 - 跟进人离职\r\n2 - 离职继承中\r\n3 - 离职继承完成',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `corp_id` (`corp_id`,`chat_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信群';

#
# Structure for table "eb_work_group_chat_auth"
#

CREATE TABLE `eb_work_group_chat_auth` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '二维码名称',
  `auth_group_chat` tinyint(1) NOT NULL DEFAULT '0' COMMENT '自动建群0=关闭，1=开启',
  `chat_id` varchar(1000) NOT NULL DEFAULT '' COMMENT '群聊chat_id',
  `group_name` varchar(100) NOT NULL DEFAULT '' COMMENT '群名称',
  `group_num` int(11) NOT NULL DEFAULT '0' COMMENT '群序列号',
  `label` varchar(255) NOT NULL DEFAULT '' COMMENT '客户标签',
  `config_id` varchar(64) DEFAULT NULL COMMENT '配置id',
  `qr_code` varchar(255) DEFAULT NULL COMMENT '联系二维码的UR',
  `create_time` int(11) NOT NULL COMMENT '创建',
  `update_time` int(11) NOT NULL COMMENT '更新',
  `delete_time` int(11) DEFAULT NULL COMMENT '删除',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信自动拉群';

#
# Structure for table "eb_work_group_chat_member"
#

CREATE TABLE `eb_work_group_chat_member` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL DEFAULT '0' COMMENT '企业群ID',
  `userid` varchar(64) NOT NULL COMMENT '群成员id',
  `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '成员类型。\r\n1 - 企业成员\r\n2 - 外部联系人',
  `unionid` varchar(64) NOT NULL DEFAULT '' COMMENT '微信开放平台的唯一身份标识（微信unionid）',
  `join_time` int(11) NOT NULL DEFAULT '0' COMMENT '入群时间',
  `join_scene` tinyint(1) NOT NULL DEFAULT '0' COMMENT '入群方式。\r\n1 - 由群成员邀请入群（直接邀请入群）\r\n2 - 由群成员邀请入群（通过邀请链接入群）\r\n3 - 通过扫描群二维码入群',
  `invitor_userid` varchar(64) NOT NULL DEFAULT '' COMMENT '邀请者。目前仅当是由本企业内部成员邀请入群时会返回该值',
  `group_nickname` varchar(100) NOT NULL DEFAULT '' COMMENT '在群里的昵称',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '名字。仅当 need_name = 1 时返回',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1=在群中,0=已退群',
  `chat_sum` int(11) NOT NULL DEFAULT '0' COMMENT '当前群人数',
  `retreat_chat_num` int(11) NOT NULL DEFAULT '0' COMMENT '当前退群人数',
  `state` varchar(100) DEFAULT NULL,
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `group_id` (`group_id`),
  KEY `group_id_2` (`group_id`,`userid`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信群成员列表';

#
# Structure for table "eb_work_group_chat_statistic"
#

CREATE TABLE `eb_work_group_chat_statistic` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL DEFAULT '0' COMMENT '群id',
  `today_sum` int(11) NOT NULL DEFAULT '0' COMMENT '今日新增人员',
  `today_return_sum` int(11) NOT NULL DEFAULT '0' COMMENT '今日退群人员',
  `chat_sum` int(11) NOT NULL DEFAULT '0' COMMENT '当前群人员',
  `chat_return_sum` int(11) NOT NULL DEFAULT '0' COMMENT '当前退群人员',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `group_id` (`group_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信群统计';

#
# Structure for table "eb_work_group_msg_relation"
#

CREATE TABLE `eb_work_group_msg_relation` (
  `template_id` int(11) NOT NULL DEFAULT '0' COMMENT '群发模板id',
  `msg_id` varchar(64) NOT NULL DEFAULT '' COMMENT '群发消息id'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='企业群发消息id关联表';

#
# Structure for table "eb_work_group_msg_send_result"
#

CREATE TABLE `eb_work_group_msg_send_result` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `msg_id` varchar(64) NOT NULL DEFAULT '' COMMENT '消息id',
  `external_userid` varchar(64) DEFAULT NULL COMMENT '外部联系人userid，群发消息到企业的客户群不返回该字段',
  `chat_id` varchar(64) DEFAULT NULL COMMENT '外部客户群id，群发消息到客户不返回该字段',
  `userid` varchar(64) NOT NULL DEFAULT '' COMMENT '企业服务人员的userid',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0-未发送 1-已发送 2-因客户不是好友导致发送失败 3-因客户已经收到其他群发消息导致发送失败',
  `send_time` int(11) NOT NULL DEFAULT '0' COMMENT '发送时间，发送状态为1时返回',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `status` (`status`),
  KEY `msg_id` (`msg_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业群发记录';

#
# Structure for table "eb_work_group_msg_task"
#

CREATE TABLE `eb_work_group_msg_task` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `msg_id` varchar(64) NOT NULL DEFAULT '' COMMENT '消息id',
  `userid` varchar(64) NOT NULL DEFAULT '' COMMENT '成员id',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态0-未发送 2-已发送',
  `send_time` int(11) NOT NULL DEFAULT '0' COMMENT '发送时间',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `msg_id` (`msg_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='群发成员发送任务';

#
# Structure for table "eb_work_group_template"
#

CREATE TABLE `eb_work_group_template` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=客户群发，1=客户群群发',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '名称',
  `userids` text COMMENT '成员userid',
  `client_type` tinyint(1) DEFAULT '0' COMMENT '0=全部客户，1=筛选客户',
  `where_time` varchar(100) NOT NULL DEFAULT '' COMMENT '筛选时间',
  `where_label` text COMMENT '筛选标签',
  `where_not_label` text COMMENT '筛选排除标签',
  `template_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=立即发送，1=定时发送',
  `send_time` int(11) DEFAULT '0' COMMENT '定时发送时间',
  `send_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否发送1=已发送，2=正在发送中，0=没有发送',
  `welcome_words` text COMMENT '群发内容',
  `fail_external_userid` text COMMENT '发送失败的客户userid',
  `fail_message` VARCHAR(255) NULL DEFAULT NULL COMMENT '发送失败原因',
  `create_time` int(11) NOT NULL DEFAULT '0',
  `update_time` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `type` (`type`),
  KEY `template_type` (`template_type`,`send_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信群发';

#
# Structure for table "eb_work_label"
#

CREATE TABLE `eb_work_label` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `corp_id` varchar(18) NOT NULL DEFAULT '' COMMENT '企业微信id',
  `group_id` int(11) NOT NULL DEFAULT '0' COMMENT '标签组id',
  `group_name` varchar(50) NOT NULL DEFAULT '' COMMENT '标签组名称',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '标签名称',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间 ',
  PRIMARY KEY (`id`),
  KEY `group_id` (`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='企业微信标签';

#
# Structure for table "eb_work_media"
#

CREATE TABLE `eb_work_media` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `md5_path` varchar(32) DEFAULT NULL COMMENT '本地路径md5值',
  `type` enum('image','voice','video','file') DEFAULT 'image' COMMENT '素材类型',
  `upload_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=临时素材附件,1=朋友圈附件,2=商品附件',
  `path` varchar(255) DEFAULT NULL COMMENT '本地文件路径',
  `media_id` varchar(255) DEFAULT NULL COMMENT '媒体文件上传后获取的唯一标识',
  `url` varchar(255) DEFAULT NULL COMMENT '永久素材路径',
  `temporary` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=永久，1=非永久',
  `valid_time` int(11) NOT NULL DEFAULT '0' COMMENT '有效期',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '添加时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `type` (`type`,`md5_path`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信素材';

#
# Structure for table "eb_work_member"
#

CREATE TABLE `eb_work_member` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `corp_id` varchar(18) NOT NULL DEFAULT '' COMMENT '企业微信id',
  `userid` varchar(64) NOT NULL DEFAULT '' COMMENT '成员UserID',
  `uid` int(11) NOT NULL DEFAULT '0' COMMENT '商城uid',
  `name` varchar(64) CHARACTER SET utf8mb4 NOT NULL DEFAULT '' COMMENT '成员名称',
  `position` varchar(50) NOT NULL DEFAULT '' COMMENT '职务信息',
  `mobile` varchar(11) NOT NULL DEFAULT '' COMMENT '手机号码',
  `gender` tinyint(1) NOT NULL DEFAULT '0' COMMENT '性别。0表示未定义，1表示男性，2表示女性',
  `email` varchar(50) NOT NULL DEFAULT '' COMMENT '邮箱',
  `biz_mail` varchar(50) NOT NULL DEFAULT '' COMMENT '企业邮箱',
  `direct_leader` varchar(500) DEFAULT NULL COMMENT '直属上级UserID',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像url',
  `thumb_avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像缩略图url',
  `telephone` varchar(50) NOT NULL DEFAULT '' COMMENT '座机',
  `alias` varchar(30) NOT NULL DEFAULT '' COMMENT '别名',
  `enable` tinyint(1) NOT NULL DEFAULT '0' COMMENT '启用/禁用成员。1表示启用成员，0表示禁用成员',
  `is_leader` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否是领导',
  `hide_mobile` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否隐藏手机号',
  `address` varchar(255) NOT NULL DEFAULT '' COMMENT '地址',
  `open_userid` varchar(64) NOT NULL DEFAULT '' COMMENT '全局唯一',
  `main_department` tinyint(1) NOT NULL DEFAULT '0' COMMENT '主部门',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '激活状态: 1=已激活，2=已禁用，4=未激活，5=退出企业',
  `qr_code` varchar(255) NOT NULL DEFAULT '' COMMENT '员工个人二维码',
  `external_position` varchar(100) NOT NULL DEFAULT '' COMMENT '对外职务',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `userid` (`userid`) USING BTREE,
  KEY `corp_id` (`corp_id`),
  KEY `corp_id_2` (`corp_id`,`userid`),
  KEY `mobile` (`mobile`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信成员';

#
# Structure for table "eb_work_member_other"
#

CREATE TABLE `eb_work_member_other` (
  `member_id` int(11) NOT NULL DEFAULT '0' COMMENT '企业成员id',
  `extattr` longtext COMMENT '扩展属性',
  `external_profile` longtext COMMENT '成员对外属性',
  UNIQUE KEY `member_id` (`member_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='企业微信成员其他信息';

#
# Structure for table "eb_work_member_relation"
#

CREATE TABLE `eb_work_member_relation` (
  `member_id` int(11) NOT NULL DEFAULT '0' COMMENT '员工ID',
  `department` int(11) NOT NULL DEFAULT '0' COMMENT '所属部门',
  `srot` int(11) NOT NULL DEFAULT '0' COMMENT '排序',
  `is_leader_in_dept` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否为部门负责人',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  KEY `member_id` (`member_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='企业成员关联表';

#
# Structure for table "eb_work_moment"
#

CREATE TABLE `eb_work_moment` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '任务名称',
  `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0=全部成员，1=选择成员',
  `user_ids` text COMMENT '成员userid',
  `client_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '客户类型0=全部，1=筛选',
  `client_tag_list` text COMMENT '客户标签',
  `welcome_words` text COMMENT '内容',
  `send_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '发送类型',
  `send_time` int(11) NOT NULL DEFAULT '0' COMMENT '定时发送时间',
  `jobid` varchar(64) DEFAULT NULL COMMENT '任务id',
  `invalid_sender_list` text COMMENT '不合法的执行者列表，包括不存在的id以及不在应用可见范围内的部门或者成员',
  `moment_id` varchar(64) NOT NULL COMMENT '朋友圈id',
  `invalid_external_contact_list` text NOT NULL COMMENT '无效客户',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `jobid` (`jobid`),
  KEY `moment_id` (`moment_id`),
  KEY `send_time` (`send_time`,`send_type`,`jobid`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信发送朋友圈';

#
# Structure for table "eb_work_moment_send_result"
#

CREATE TABLE `eb_work_moment_send_result` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `moment_id` varchar(64) NOT NULL DEFAULT '' COMMENT '朋友圈id',
  `user_id` varchar(64) NOT NULL DEFAULT '' COMMENT '成员id',
  `external_userid` text COMMENT '客户ids',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '发送状态',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `moment_id` (`moment_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信朋友圈发送情况';

#
# Structure for table "eb_work_welcome"
#

CREATE TABLE `eb_work_welcome` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` tinyint(1) NOT NULL COMMENT '0=通用,1=指定员工',
  `content` text COMMENT '消息内容',
  `attachments` text COMMENT '欢迎语消息体',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序',
  `create_time` int(11) NOT NULL DEFAULT '0' COMMENT '创建时间',
  `update_time` int(11) NOT NULL DEFAULT '0' COMMENT '更新时间',
  `delete_time` int(11) DEFAULT NULL COMMENT '删除时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='企业微信欢迎语';

#
# Structure for table "eb_work_welcome_relation"
#

CREATE TABLE `eb_work_welcome_relation` (
  `welcome_id` int(11) NOT NULL COMMENT '欢迎语id',
  `userid` varchar(64) NOT NULL DEFAULT '' COMMENT '用户userid',
  KEY `welcome_id` (`welcome_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='欢迎语辅助表';

INSERT INTO `eb_system_config_tab` (`id`, `is_store`, `pid`, `title`, `eng_title`, `status`, `info`, `icon`, `type`, `sort`) VALUES
(85, '0', '0', '企业微信', 'work', '1', '0', '', '0', '0'),
(88, 0, 65, 'ERP配置', 'erp_config', 1, 0, '', 0, 0);

INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES
(null, 0, 'wechat_work_build_secret', 'text', 'input', 85, '', 1, '', 100, 0, '', '应用Secret', '企业微信自建应用secret，可前往【应用管理】自建应用应用内查看secret', 0, 1),
(null, 0, 'wechat_work_build_agent_id', 'text', 'input', 85, '', 1, '', 100, 0, '', '应用AgentId', '企业微信自建应用AgentId，可前往【应用管理】进行自建应用', 0, 1),
(null, 0, 'wechat_work_user_secret', 'text', 'input', 85, '', 1, '', 100, 0, '', 'Secret', '企业微信客户secret，可前往【客户与上下游】查看secret', 0, 1),
(null, 0, 'wechat_work_aes_key', 'text', 'input', 85, '', 1, '', 100, 0, '', 'EncodingAESKey', '企业微信通讯录EncodingAESKey', 0, 1),
(null, 0, 'wechat_work_token', 'text', 'input', 85, '', 1, '', 100, 0, '', 'Token', '通讯录事件接收服务器token', 0, 1),
(null, 0, 'wechat_work_address_secret', 'text', 'input', 85, '', 1, '', 100, 0, '', 'Secret', '通讯录Secret，可前往企业微信【管理工具】->【通讯录同步】查看secret', 0, 1),
(null, 0, 'wechat_work_corpid', 'text', 'input', 85, '', 1, '', 100, 0, '', '企业ID', '企业微信ID，前往企业微信后台【我的企业】企业信息中可查看', 0, 1),
(NULL, '0', 'links_open', 'radio', '', '74', '1=>开启\r\n0=>关闭', '1', '', '0', '0', '1', '友情链接开关', '友情链接开关', '0', '1'),
(NULL, 0, 'erp_open', 'radio', '', 88, '1=>开启\n0=>关闭', 1, '', 0, 0, '0', '是否开启ERP', '是否开启ERP', 0, 1),
(NULL, 0, 'erp_type', 'radio', '', 88, '0=>未选择\n1=>聚水潭', 1, '', 0, 0, '1', '接口选择', 'ERP接口选择', 0, 1),
(NULL, 0, 'jst_appkey', 'text', 'input', 88, '', 1, '', 100, 0, '', '聚水潭AppKey', '聚水潭AppKey', 0, 1),
(NULL, 0, 'jst_appsecret', 'text', 'input', 88, '', 1, '', 100, 0, '', '聚水潭AppSecret', '聚水潭AppSecret', 0, 1),
(NULL, 0, 'jst_default_shopid', 'text', 'input', 88, '', 1, '', 100, 0, '', '聚水潭平台店铺ID', '聚水潭平台店铺ID', 0, 1),
(NULL, '0', 'jst_login_account', 'text', 'input', '88', '', '1', '', '100', '0', '""', '聚水潭授权账号', '聚水潭开放平台授权登录账号', '0', '1'),
(NULL, '0', 'jst_login_password', 'text', 'input', '88', '', '1', '', '100', '0', '""', '聚水潭授权密码', '聚水潭开放平台授权登录的密码', '0', '1'),
(null, 0, 'withdraw_fee', 'text', 'input', 78, '', 1, '', 100, 0, '20', '提现手续费（%）', '提现金额百分比（0~100）%，例如：提现100，手续费20%，实际到账100 * （1-20/100）', 0, 1),
(null, '0', 'links_list', 'textarea', '', '74', '', '1', '', '100', '5', '', '友情链接列表', '友情链接列表', '0', '1');

ALTER TABLE `eb_system_store_staff` ADD `is_cashier` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否收银员1=是，0=否	' AFTER `is_manager`;

ALTER TABLE `eb_store_product_log` ADD `delete_time` TIMESTAMP NULL DEFAULT NULL COMMENT '删除时间';


-- 增加优惠活动地址
INSERT INTO `eb_page_link` (`id`, `cate_id`, `type`, `name`, `url`, `param`, `example`, `status`, `sort`, `add_time`) VALUES
(null, 6, 7, '限时折扣', '/pages/activity/discount/index?promotions_type=1', ' ', '/pages/activity/discount/index?promotions_type=1', 1, 0, 1626837579),
(null, 6, 7, '第N件N折', '/pages/activity/discount/index?promotions_type=2', ' ', '/pages/activity/discount/index?promotions_type=2', 1, 0, 1626837579),
(null, 6, 7, '满减满折', '/pages/activity/discount/index?promotions_type=3', ' ', '/pages/activity/discount/index?promotions_type=3', 1, 0, 1626837579),
(null, 6, 7, '满送活动', '/pages/activity/discount/index?promotions_type=4', ' ', '/pages/activity/discount/index?promotions_type=4', 1, 0, 1626837579);

-- 修改pc LOGO建议尺寸
UPDATE `eb_system_config` set `desc` = '建议尺寸：140 * 60px' where `menu_name` = 'pc_logo';
UPDATE `eb_system_config` set `desc` = '开启后下单页面支持到店核销，需要在门店->门店列表中增加门店且开启核销，关闭则隐藏此功能' where `menu_name` = 'store_self_mention';

ALTER TABLE `eb_system_menus` CHANGE `icon` `icon` VARCHAR(50) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '' COMMENT '图标';

ALTER TABLE `eb_store_order_invoice` ADD `invoice_amount` DECIMAL(8,2) NOT NULL DEFAULT '0' COMMENT '开票金额' AFTER `invoice_number`;
-- 开票记录增加是否删除
ALTER TABLE `eb_store_order_invoice` ADD `is_del` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否删除' AFTER `invoice_time`;


ALTER TABLE `eb_system_store` ADD `erp_shop_id` INT(11) NULL DEFAULT NULL COMMENT 'EPR门店id' AFTER `id`;

-- 修改表名
RENAME TABLE `eb_page_categroy` TO `eb_page_category`;


-- 增加配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`, `upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`) VALUES (NULL, '0', 'start_login_logo', 'upload', '', '27', '', '1', '', '0', '0', '\"\"', '门店登录LOGO', '门店登录页面右上角LOGO，建议尺寸：170x50', '0', '1');

ALTER TABLE `eb_store_branch_product_attr_value` ADD `code` varchar(50) NOT NULL DEFAULT '' COMMENT '商品编码' AFTER `bar_code`;
ALTER TABLE `eb_store_order` ADD `erp_id` int(10) NOT NULL DEFAULT '0' COMMENT 'ERP内部单号' AFTER `give_coupon`;
ALTER TABLE `eb_store_order` ADD `erp_order_id`varchar(32) NOT NULL DEFAULT '' COMMENT 'ERP订单ID' AFTER `erp_id`;
