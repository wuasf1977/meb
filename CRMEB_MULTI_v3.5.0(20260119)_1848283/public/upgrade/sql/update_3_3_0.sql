-- 用户申请记录
ALTER TABLE `eb_system_user_apply` ADD `province` varchar(64) NOT NULL DEFAULT '' COMMENT '申请地址所在省' AFTER `name`;
ALTER TABLE `eb_system_user_apply` ADD `city` varchar(64) NOT NULL DEFAULT '' COMMENT '申请地址所在市' AFTER `province`;
ALTER TABLE `eb_system_user_apply` ADD `street` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '申请地址镇/街道' AFTER `city`;
ALTER TABLE `eb_system_user_apply` ADD `city_id` int(11) NOT NULL DEFAULT '0' COMMENT '城市id' AFTER `street`;
ALTER TABLE `eb_system_user_apply` ADD `district` varchar(64) NOT NULL DEFAULT '' COMMENT '申请地址所在区' AFTER `city_id`;
ALTER TABLE `eb_system_user_apply` ADD `detail` varchar(256) NOT NULL DEFAULT '' COMMENT '申请详细地址' AFTER `district`;
ALTER TABLE `eb_system_user_apply` ADD `longitude` varchar(16) NOT NULL DEFAULT '0' COMMENT '经度' AFTER `detail`;
ALTER TABLE `eb_system_user_apply` ADD `latitude` varchar(16) NOT NULL DEFAULT '0' COMMENT '纬度' AFTER `longitude`;

-- 门店调价开关
ALTER TABLE `eb_system_store` ADD `product_change_price_status` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '自主调价1:开启0:关闭' AFTER `product_category_status`;

-- 商品条件区间
ALTER TABLE `eb_store_product_attr_value` ADD `price_range_status` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否允许调价1：允许0不允许' AFTER `price`;
ALTER TABLE `eb_store_product_attr_value` ADD `price_range_min` DECIMAL(12,2) NOT NULL DEFAULT '0.00' COMMENT '调价区间：最小值' AFTER `price_range_status`;
ALTER TABLE `eb_store_product_attr_value` ADD `price_range_max` DECIMAL(12,2) NOT NULL DEFAULT '0.00' COMMENT '调价区间：最大值' AFTER `price_range_min`;

-- 订单表
ALTER TABLE `eb_store_order` ADD `delivery_time` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '送达时间' AFTER `delivery_uid`;
ALTER TABLE `eb_store_order` ADD `delivery_voucher` varchar(256) NULL DEFAULT NULL COMMENT '送达文字说明' AFTER `delivery_time`;
ALTER TABLE `eb_store_order` ADD `delivery_voucher_img` text NULL DEFAULT NULL COMMENT '图片凭证' AFTER `delivery_voucher`;

-- 角色
ALTER TABLE `eb_system_role` CHANGE `type` `type` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '类型：0平台1:门店2:供应商3:代理商';
ALTER TABLE `eb_system_role` CHANGE `relation_id` `relation_id` INT NOT NULL DEFAULT '0' COMMENT '门店、供应商、代理商id';

-- 管理员
ALTER TABLE `eb_system_admin`  ADD `uid` INT(10) NOT NULL DEFAULT '0' COMMENT '用户UID'  AFTER `id`;
ALTER TABLE `eb_system_admin` CHANGE `admin_type` `admin_type` TINYINT NOT NULL DEFAULT '0' COMMENT '管理员类型 0平台 1门店 2供应商3、代理商';
UPDATE `eb_system_admin` SET `admin_type` = '0' WHERE `admin_type` = 1;
UPDATE `eb_system_admin` SET `admin_type` = '1' WHERE `admin_type` = 2;
UPDATE `eb_system_admin` SET `admin_type` = '2' WHERE `admin_type` = 4;

INSERT INTO `eb_system_config_tab` (`id`, `is_store` ,`pid`, `title`, `eng_title`, `status`, `info`, `icon`, `type`, `sort`) VALUES
(NULL, 0, 0, '社区设置', 'community_settings', '1', '0', '', '0', '0'),
(NULL, 0, 0, '社区运营', 'community_operations', '1', '0', '', '0', '0');

SELECT `id` as ct1 FROM `eb_system_config_tab` WHERE `eng_title`='community_settings' LIMIT 1 into @ct1;
SELECT `id` as ct2 FROM `eb_system_config_tab` WHERE `eng_title`='community_operations' LIMIT 1 into @ct2;
SELECT `id` as ct3 FROM `eb_system_config_tab` WHERE `eng_title`='store_base' LIMIT 1 into @ct3;

-- 社区相关配置
INSERT INTO `eb_system_config` (`id`, `is_store`, `menu_name`, `type`, `input_type`, `config_tab_id`, `parameter`,`upload_type`, `required`, `width`, `high`, `value`, `info`, `desc`, `sort`, `status`)VALUES
(NULL, '0', 'community_status', 'radio', '', @ct1, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '社区功能','控制商城社区功能的开启与关闭', 0, 1),
(NULL, '0', 'community_verify', 'radio', '', @ct1, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '图文审核','发布的图文内容是否需要审核', 0, 1),
(NULL, '0', 'community_video_verify', 'radio', '', @ct1, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '短视频审核','发布的短视频内容是否需要审核', 0, 1),
(NULL, '0', 'community_comment_status', 'radio', '', @ct1, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '社区评论','控制商城评论功能模块的开启与关闭。关闭后用户无法查看内容评论', 0, 1),
(NULL, '0', 'community_comment_add', 'radio', '', @ct1, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '评论新增','关闭后用户无法新增评论，之前的评论仍可查看', 0, 1),
(NULL, '0', 'community_comment_verify', 'radio', '', @ct1, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '评论审核','控制社区内容评论是否需要审核', 0, 1),
(NULL, '0', 'community_exp', 'radio', '', @ct2, '1=>开启\n0=>关闭', 1, '', 0, 0, '0', '赠送经验', '赠送经验', 70, 1),
(NULL, '0', 'community_exp_restrict', 'text', 'number', @ct2, '', 1, '', 100, 0, '\"0\"', '每人每天经验上限', '用户每日通过发布种草内容可获得的经验上限，为空时不限制', 50, 1),
(NULL, '0', 'community_exp_num', 'text', 'number', @ct2, '', 1, '', 0, 0, '\"0\"', '单次赠送经验', '用户成功发布一条种草内容后赠送的经验数量', 60, 1),
(NULL, '0', 'community_integral', 'radio', '', @ct2, '1=>开启\n0=>关闭', 1, '', 0, 0, '0', '赠送积分', '赠送积分', 100, 1),
(NULL, '0', 'community_integral_restrict', 'text', 'number', @ct2, '', 1, '', 0, 0, '\"0\"', '每人每天积分上限', '用户每日通过发布种草内容可获得积分上限，为0时不限制', 80, 1),
(NULL, '0', 'community_integral_num', 'text', 'number', @ct2, '', 1, '', 0, 0, '\"0\"', '单次赠送积分', '用户成功发布一条种草内容后赠送的积分数量', 90, 1),
(NULL, '0', 'cross_store_verification', 'radio', '', @ct3, '1=>开启\n0=>关闭', 0, '', 0, 0, '0', '跨店核销','开启后，支持预约、卡项、次卡类型的商品在适用门店内跨店核销', 0, 1);

-- 更改短视频表
RENAME TABLE `eb_video` TO `eb_community`;

-- 社区表增加字段
ALTER TABLE `eb_community` ADD `community_user_id` int(11) NOT NULL DEFAULT '0' COMMENT '社区用户id'  AFTER `relation_id`;
ALTER TABLE `eb_community` ADD `content_type` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '内容类型：1：图文2：视频' AFTER `community_user_id`;
ALTER TABLE `eb_community` ADD `title` VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '标题' AFTER `content_type`;
ALTER TABLE `eb_community` ADD `slider_image` LONGTEXT NULL DEFAULT NULL COMMENT '图集' AFTER `video_url`;
ALTER TABLE `eb_community` CHANGE `desc` `content` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '内容详情' AFTER `slider_image`;
ALTER TABLE `eb_community` ADD `topic_id` LONGTEXT NULL DEFAULT NULL COMMENT '关联话题ids' AFTER `content`;
ALTER TABLE `eb_community` ADD `refusal` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '拒绝理由' AFTER `is_verify`;
ALTER TABLE `eb_community` ADD `verify_time` INT(10) NOT NULL DEFAULT '0' COMMENT '审核时间'  AFTER `is_del`;
ALTER TABLE `eb_community` ADD `star` tinyint(1) DEFAULT '1' COMMENT '星级排序' AFTER `share_num`;
ALTER TABLE `eb_community` ADD `status` TINYINT(1) NOT NULL DEFAULT '1' COMMENT '状态' AFTER `is_show`;


-- 修改原来短视频内容类型
UPDATE `eb_community` set `content_type` = 2;

-- 更改短视频评论表
RENAME TABLE `eb_video_comment` TO `eb_community_comment`;
-- 社区评论表加字段
ALTER TABLE `eb_community_comment` CHANGE `video_id` `community_id` int(11) NOT NULL DEFAULT '0' COMMENT '社区内容id';
ALTER TABLE `eb_community_comment` CHANGE `type` `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '类型：0:平台1:门店2:用户 3虚拟';
ALTER TABLE `eb_community_comment` ADD `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联门店ID'  AFTER `type`;
ALTER TABLE `eb_community_comment` ADD `reply_id` int(11) NOT NULL DEFAULT '0' COMMENT '帖子评论 id'  AFTER `uid`;
ALTER TABLE `eb_community_comment` ADD `reply_uid` int(11) NOT NULL DEFAULT '0' COMMENT '帖子评论 uid'  AFTER `reply_id`;
ALTER TABLE `eb_community_comment` ADD `comment_reply_id` int(11) NOT NULL DEFAULT '0' COMMENT '评论回复id'  AFTER `reply_uid`;
ALTER TABLE `eb_community_comment` ADD `comment_reply_uid` int(11) NOT NULL DEFAULT '0' COMMENT '评论回复用户uid'  AFTER `comment_reply_id`;
ALTER TABLE `eb_community_comment` ADD `comment_num` INT(10) NOT NULL DEFAULT '0' COMMENT '评论数量'  AFTER `avatar`;
ALTER TABLE `eb_community_comment` ADD `is_verify` TINYINT(1) NOT NULL DEFAULT '0' COMMENT '是否审核：-2强制下架-1未通过0未审核1:通过'  AFTER `city`;
ALTER TABLE `eb_community_comment` ADD `is_show` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否显示 1 正常 2 下架'  AFTER `is_verify`;

ALTER TABLE `eb_community_comment` DROP COLUMN `pid`;

-- 删除索引
ALTER TABLE `eb_community_comment` DROP INDEX `pid`;
ALTER TABLE `eb_community_comment` DROP INDEX `video_id`;

-- 创建新索引
ALTER TABLE `eb_community_comment` ADD INDEX `reply_id` (`reply_id`);
ALTER TABLE `eb_community_comment` ADD INDEX `community_id` (`community_id`);

--
-- 表的结构 `eb_community_topic`
--
CREATE TABLE IF NOT EXISTS `eb_community_topic` (
    `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
    `name` varchar(100) NOT NULL DEFAULT '' COMMENT '话题',
    `icon` varchar(128) NOT NULL DEFAULT '' COMMENT '图标',
    `sort` int(11) unsigned NOT NULL DEFAULT '0',
    `is_recommend` tinyint(11) NOT NULL DEFAULT '0' COMMENT '推荐',
    `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '类型,1 后台,2 用户',
    `use_num` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '使用次数',
    `view_num` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '浏览量',
    `status` tinyint(2) NOT NULL DEFAULT '1' COMMENT '是否显示',
    `is_del` tinyint(2) NOT NULL DEFAULT '0',
    `add_time` int(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8 COMMENT='社区话题';


--
-- eb_community_relevance
--
CREATE TABLE IF NOT EXISTS `eb_community_relevance`
(
    `id`       int(11) NOT NULL AUTO_INCREMENT,
    `left_id`  int(11) NOT NULL DEFAULT '0',
    `right_id` int(11) NOT NULL DEFAULT '0',
    `type`     varchar(32) NOT NULL,
    PRIMARY KEY (`id`),
    KEY        `left_id` (`left_id`) USING BTREE,
    KEY        `right_id` (`right_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社区关联表';

--
-- eb_community_user
--
CREATE TABLE IF NOT EXISTS `eb_community_user` (
    `id` INT(10) NOT NULL AUTO_INCREMENT,
    `type` tinyint (1) NOT NULL DEFAULT '2' COMMENT '类型：0:平台1:门店2:用户',
    `relation_id` INT(10) NOT NULL DEFAULT '0' COMMENT '关联平台管理门店ID、用户UID',
    `nickname` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '昵称',
    `avatar` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '图像',
    `desc` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '简介',
    `community_num` INT(10) NOT NULL DEFAULT '0' COMMENT '帖子数量',
    `follow_num` INT(10) NOT NULL DEFAULT '0' COMMENT '关注数量',
    `fans_num` INT(10) NOT NULL DEFAULT '0' COMMENT '粉丝数量',
    `friend_num` INT(10) NOT NULL DEFAULT '0' COMMENT '好友数量',
    `like_num` INT(10) NOT NULL DEFAULT '0' COMMENT '获得点赞数量',
    `status` tinyint (1) NOT NULL DEFAULT '1' COMMENT '状态',
    `is_del` tinyint (1) NOT NULL DEFAULT '0' COMMENT '是否删除',
    `add_time` INT(10) NOT NULL DEFAULT '0' COMMENT '添加时间',
    PRIMARY KEY (`id`)
) ENGINE = InnoDB  DEFAULT CHARSET = utf8 COMMENT = '社区用户';


--
-- 社区记录表
--
CREATE TABLE IF NOT EXISTS `eb_community_record` (
    `id` int NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    `uid` int NOT NULL DEFAULT '0' COMMENT '用户ID',
    `type` tinyint (1) NOT NULL DEFAULT '2' COMMENT '类型：0:平台1:门店2:用户',
    `relation_id` int NOT NULL DEFAULT '0' COMMENT '关联平台管理门店ID、用户UID',
    `record` tinyint NOT NULL DEFAULT '1' COMMENT '记录类型：1-点赞, 2-评论, 3-关注',
    `link_id` int NOT NULL DEFAULT '0' COMMENT '关联帖子ID',
    `comment_id` int NOT NULL DEFAULT '0' COMMENT '关联评论ID',
    `comment_type` tinyint NOT NULL DEFAULT '0' COMMENT '评论类型：1-评论, 2-回复',
    `content` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '内容',
    `is_viewed` tinyint NOT NULL DEFAULT '0' COMMENT '是否已查看：0-未查看, 1-已查看',
    `add_time` int NOT NULL DEFAULT '0' COMMENT '添加时间(时间戳)',
    `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除',
    PRIMARY KEY (`id`)
)  ENGINE = InnoDB  DEFAULT CHARSET = utf8 COMMENT = '社区记录表';


-- 加门店审核提醒
INSERT INTO `eb_system_notification` (`id`, `mark`, `name`, `title`, `is_system`, `is_app`, `is_wechat`, `is_routine`, `is_sms`, `is_ent_wechat`, `system_title`, `system_text`, `app_id`, `wechat_id`, `routine_id`, `sms_id`, `sms_text`, `ent_wechat_text`, `variable`, `url`, `type`, `add_time`) VALUES
(NULL, 'store_verify_success', '加盟店入驻审核通过通知', '加盟店入驻审核通过提醒', 1, 0, 0, 0, 1, 0, '加盟店审核通过提醒', '您好，您{date}提交的{store}加盟店入驻申请已通过，加盟店账号：{phone}, 密码：{pwd}，请前往{site_name}商城查看。', 0, '0', '0', 1019953512, '您好，您{date}提交的{store}加盟店入驻申请已通过，加盟店账号：{phone}, 密码：{pwd}，请前往{site_name}商城查看。', '', '', '', 1, 0),
(NULL, 'store_verify_fail', '加盟店入驻审核未通过通知', '加盟店入驻未审核通过提醒', 1, 0, 0, 0, 1, 0, '加盟店审核未通过提醒', '您好，您{date}提交的{store}加盟店入驻申请审核未通过，请前往{site_name}商城—加盟店入驻页面查看。', 0, '0', '0', 1019953502, '您好，您{date}提交的{store}加盟店入驻申请审核未通过，请前往{site_name}商城—加盟店入驻页面查看。', '', '', '', 1, 0);


-- 更改门店区域表
RENAME TABLE `eb_system_store_region` TO `eb_system_region_agent`;

ALTER TABLE `eb_system_region_agent` ADD `pid` int(10) NOT NULL DEFAULT '0' COMMENT '上级ID' AFTER `id`;
ALTER TABLE `eb_system_region_agent` ADD `nickname` varchar(255) NOT NULL DEFAULT '' COMMENT '联系人姓名' AFTER `name`;
ALTER TABLE `eb_system_region_agent` ADD `phone` char(15) NOT NULL DEFAULT '' COMMENT '联系电话' AFTER `nickname`;
ALTER TABLE `eb_system_region_agent` ADD `level` tinyint(1) UNSIGNED NOT NULL DEFAULT '1' COMMENT '级别' AFTER `store_id`;

-- 链接
INSERT INTO `eb_page_link` (`id`, `cate_id`, `type`, `name`, `url`, `param`, `example`, `status`, `sort`, `add_time`) VALUES
(null, 5, 1, '加盟店入驻', '/pages/users/franchisees/index', '', '/pages/users/franchisees/index', 1, 0, 1626837579),
(NULL, 6, 8, '种草社区', '/pages/discover/discoverIndex/index', ' ', '/pages/discover/discoverIndex/index', 1, 0, 1626837579);
-- 删除之前的短视频链接
DELETE  FROM `eb_page_link` WHERE `url` = '/pages/short_video/nvueSwiper/index';


-- 区域管理
INSERT INTO `eb_system_group_data` (`id`, `gid`, `value`, `add_time`, `sort`, `status`) VALUES
(null, 54, '{\"name\":{\"type\":\"input\",\"value\":\"\\u533a\\u57df\\u7edf\\u8ba1\"},\"pic\":{\"type\":\"upload\",\"value\":\"https:\\/\\/test.pro.wuht.net\\/uploads\\/attach\\/2025\\/03\\/20250320\\/6d696ba6ef8d185c32c48072c3d61139.png\"},\"url\":{\"type\":\"input\",\"value\":\"\\/pages\\/admin\\/agent\\/index\"},\"type\":{\"type\":\"radio\",\"value\":4}}', 1751524299, 1, 1);

-- 素材管理分类
ALTER TABLE `eb_system_attachment_category` CHANGE `type` `type` TINYINT NOT NULL DEFAULT '0' COMMENT '类型 0平台 1门店 2供应商 3代理商';
UPDATE `eb_system_attachment_category` SET `type` = '0' WHERE `type` = 1;
UPDATE `eb_system_attachment_category` SET `type` = '1' WHERE `type` = 2;
UPDATE `eb_system_attachment_category` SET `type` = '2' WHERE `type` = 4;
-- 素材管理
ALTER TABLE `eb_system_attachment` CHANGE `type` `type` TINYINT NOT NULL DEFAULT '0' COMMENT '类型 0平台 1门店 2供应商 3代理商';
UPDATE `eb_system_attachment` SET `type` = '0' WHERE `type` = 1;
UPDATE `eb_system_attachment` SET `type` = '1' WHERE `type` = 2;
UPDATE `eb_system_attachment` SET `type` = '2' WHERE `type` = 4;

-- 用户账单加发帖时间
ALTER TABLE `eb_user_bill` ADD `obtain_time` int NOT NULL DEFAULT '0' COMMENT '获得时间(用于发布帖子时间)'  AFTER `frozen_time`;

ALTER TABLE `eb_store_order_writeoff` ADD `service_type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '类型：0:店员 1:前端客服 2:后台管理员 3:配送员'  AFTER `staff_id`;

-- 商品记录表
ALTER TABLE `eb_store_product_log` ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID' AFTER `product_id`;
ALTER TABLE `eb_store_visit` ADD `store_id` INT(10) NOT NULL DEFAULT '0' COMMENT '门店ID' AFTER `product_id`;

--
-- 用户导入
--
CREATE TABLE IF NOT EXISTS `eb_import_record` (
`id` int NOT NULL AUTO_INCREMENT,
`name` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '文件名称',
`type` varchar(32) COLLATE utf8mb4_general_ci NOT NULL COMMENT '类型 user: 用户 goods: 商品',
`status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态 0:正在导入 1:已完成 -1:导入失败',
`total_count` int(10) NOT NULL DEFAULT '0' COMMENT '总条数',
`jump_count` int(10) NOT NULL DEFAULT '0' COMMENT '跳过条数',
`fail_count` int(10) NOT NULL DEFAULT '0' COMMENT '失败条数',
`down_count` int(10) NOT NULL DEFAULT '0' COMMENT '下载次数',
`admin_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '管理员id',
`admin_name` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '操作人',
`is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除',
`add_time` int NOT NULL COMMENT '添加时间',
PRIMARY KEY (`id`)
) ENGINE = InnoDB  DEFAULT CHARSET = utf8 COMMENT = '导入记录';

--
-- 用户导入错误信息表
--

CREATE TABLE IF NOT EXISTS `eb_import_record_error` (
 `id` int NOT NULL AUTO_INCREMENT,
 `record_id` int NOT NULL DEFAULT '0' COMMENT '记录 id',
 `original_data` text COLLATE utf8mb4_general_ci COMMENT '原数据 json',
 `fail_msg` varchar(512) COLLATE utf8mb4_general_ci NOT NULL COMMENT '错误信息',
PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4  COMMENT = '导入错误信息表';
