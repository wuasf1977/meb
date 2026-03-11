-- 对外接口账号表
ALTER TABLE eb_out_account
  ADD COLUMN `rules` text NULL DEFAULT NULL COMMENT '权限' AFTER `status`,
  ADD COLUMN `push_open` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否推送',
  ADD COLUMN `push_account` varchar(255) NOT NULL COMMENT '推送账号',
  ADD COLUMN `push_password` varchar(255) NOT NULL COMMENT '推送密码',
  ADD COLUMN `push_token_url` varchar(255) NOT NULL COMMENT '获取推送token接口',
  ADD COLUMN `user_update_push` varchar(255) NOT NULL COMMENT '用户推送接口',
  ADD COLUMN `order_create_push` varchar(255) NOT NULL DEFAULT '' COMMENT '订单创建推送接口',
  ADD COLUMN `order_pay_push` varchar(255) NOT NULL DEFAULT '' COMMENT '订单支付推送接口',
  ADD COLUMN `refund_create_push` varchar(255) NOT NULL DEFAULT '' COMMENT '售后订单创建推送接口',
  ADD COLUMN `refund_cancel_push` varchar(255) NOT NULL DEFAULT '' COMMENT '售后订单取消推送接口';

--
-- 表的结构 `eb_out_interface`
--

CREATE TABLE IF NOT EXISTS `eb_out_interface` (
    `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `pid` int(11) NOT NULL DEFAULT '0' COMMENT '父级pid',
    `type` tinyint(1) NOT NULL DEFAULT '0' COMMENT '0菜单，1接口',
    `name` varchar(255) NOT NULL DEFAULT '' COMMENT '接口名称',
    `describe` text NULL DEFAULT NULL COMMENT '功能描述',
    `method` varchar(255) NOT NULL DEFAULT '' COMMENT '接口类型',
    `url` varchar(255) NOT NULL DEFAULT '' COMMENT '接口地址',
    `request_params` LONGTEXT NULL DEFAULT NULL COMMENT '请求参数',
    `return_params` LONGTEXT NULL DEFAULT NULL COMMENT '返回参数',
    `request_example` LONGTEXT NULL DEFAULT NULL COMMENT '请求示例',
    `return_example` LONGTEXT NULL DEFAULT NULL COMMENT '返回示例',
    `error_code` LONGTEXT NULL DEFAULT NULL COMMENT '错误返回',
    `is_del` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否删除',
    PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='对外接口';
