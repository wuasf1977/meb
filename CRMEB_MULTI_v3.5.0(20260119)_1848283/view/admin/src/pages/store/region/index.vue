<template>
  <!-- 区域管理 -->
  <div>
    <Card :bordered="false" dis-hover class="ivu-mt" :padding="0">
      <div class="new_card_pd">
        <!-- 筛选条件 -->
        <Form
          ref="regionFrom"
          inline
          :model="regionFrom"
          :label-width="labelWidth"
          :label-position="labelPosition"
          @submit.native.prevent
        >
          <FormItem label="区域信息：">
            <Input
              v-model="regionFrom.keyword"
              placeholder="请输入区域名称/ID"
              class="input-add"
            ></Input>
          </FormItem>
          <FormItem label="是否隔离：">
            <Select
              v-model="regionFrom.is_alone"
              placeholder="请选择"
              clearable
              @on-change="searchs"
              class="input-add"
            >
              <Option value="1">开启</Option>
              <Option value="0">关闭</Option>
            </Select>
          </FormItem>
          <FormItem label="管理员信息：">
            <Input
              v-model="regionFrom.agent_admin"
              placeholder="请输入管理员昵称/联系电话"
              class="input-add mr14"
            ></Input>
            <Button type="primary" class="mr14" @click="searchs">查询</Button>
            <Button @click="reset">重置</Button>
          </FormItem>
        </Form>
      </div>
    </Card>
    <Card :bordered="false" dis-hover class="ivu-mt">
      <!-- 相关操作 -->
      <Button type="primary" @click="add" v-auth="['admin-store-region_create']"
        >添加区域</Button
      >
      <!-- 区域列表表格 -->
      <vxe-table
        :border="false"
        class="vxeTable mt25"
        highlight-hover-row
        highlight-current-row
        :loading="loading"
        ref="xTable"
        header-row-class-name="false"
        row-id="id"
        :tree-config="{
          lazy: true,
          children: 'children',
          hasChild: 'children',
          loadMethod: loadChildrenMethod,
          reserve: true,
        }"
        :data="list"
      >
        <vxe-table-column
          field="id"
          tree-node
          title="ID"
          min-width="100"
        ></vxe-table-column>
        <vxe-table-column
          field="name"
          title="区域名称"
          min-width="240"
        ></vxe-table-column>
        <vxe-table-column
          field="admin_name"
          title="管理员"
          min-width="150"
        ></vxe-table-column>
        <vxe-table-column
          field="phone"
          title="联系方式"
          min-width="120"
        ></vxe-table-column>
        <vxe-table-column
          field="recommend_region"
          title="区域范围"
          min-width="240"
        ></vxe-table-column>
		<vxe-table-column
		  field="store_count"
		  title="门店数量"
		  min-width="240"
		></vxe-table-column>
        <vxe-table-column
          field="sort"
          title="排序"
          min-width="80"
        ></vxe-table-column>
        <vxe-table-column field="flag" title="区域隔离" min-width="100">
          <template v-slot="{ row }">
            <i-switch
              v-model="row.is_alone"
              :value="row.is_alone"
              :true-value="1"
              :false-value="0"
              :disabled="row.pid > 0"
              @on-change="onchangeIsAlone(row)"
              size="large"
            >
              <span slot="open">开启</span>
              <span slot="close">关闭</span>
            </i-switch>
          </template>
        </vxe-table-column>
        <vxe-table-column field="date" title="操作" width="170" fixed="right">
          <template v-slot="{ row }">
            <a @click="goAgent(row)">越权</a>
            <Divider type="vertical" />
            <a @click="edit(row.id)" v-auth="['admin-store-region_edit']"
              >编辑</a
            >
            <Divider v-auth="['admin-store-region_edit']" type="vertical" />
            <Dropdown @on-click="changeMenu(row, $event)" transfer>
              <a href="javascript:void(0)"
                >更多<Icon type="ios-arrow-down"></Icon
              ></a>
              <DropdownMenu slot="list">
                <DropdownItem name="1">查看门店</DropdownItem>
                <DropdownItem name="2" v-auth="['admin-store-region_delete']"
                  >删除</DropdownItem
                >
              </DropdownMenu>
            </Dropdown>
          </template>
        </vxe-table-column>
      </vxe-table>
      <div class="acea-row row-right page">
        <Page
          :total="total"
          show-elevator
          show-total
          @on-change="pageChange"
          :page-size="regionFrom.limit"
        />
      </div>
    </Card>
    <Modal
      v-model="storeModals"
      title="区域门店"
      footerHide
      scrollable
      width="900"
      @on-cancel="cancelStore"
    >
      <store-list
        ref="storelist"
        :region="regionId"
        v-if="storeModals"
      ></store-list>
    </Modal>
  </div>
</template>

<script>
import { mapState } from "vuex";
import { getRegionList, putRegionSetAlone, getAgentLogin } from "@/api/store";
import { getHeaderName, getHeaderSider, getMenuSider } from "@/libs/system";
import Setting from "@/setting";
import util from "@/libs/util";
import storeList from "@/components/storeList";
export default {
  name: "regionList",
  components: {
    storeList,
  },
  data() {
    return {
      roterPre: Setting.roterPre,
      grid: {
        xl: 7,
        lg: 7,
        md: 12,
        sm: 24,
        xs: 24,
      },
      loading: false,
      regionFrom: {
        page: 1,
        limit: 15,
        is_alone: "",
        keyword: "",
        agent_admin: "",
        pid: 0,
      },
      list: [],
      total: 0,
      storeModals: false,
      regionId: 0, //区域id
    };
  },
  computed: {
    ...mapState("admin/layout", ["isMobile"]),
    labelWidth() {
      return this.isMobile ? undefined : 96;
    },
    labelPosition() {
      return this.isMobile ? "top" : "right";
    },
  },
  created() {
    this.getList();
  },
  methods: {
    getChilden(data) {
      if (data.length && data[0].children) {
        return this.getChilden(data[0].children);
      }
      return data[0].path;
    },
    goAgent(row) {
      getAgentLogin(row.id)
        .then(async (res) => {
          localStorage.setItem(
            `adminType_${res.data.user_info.admin_type}`,
            res.data.user_info.admin_type
          );
          let expires = res.data.expires_time;
          // 记录用户登陆信息
          util.cookies.set("agent_uuid", res.data.user_info.id, {
            expires: expires,
          });
          // util.cookies.set("token", res.data.token, {
          //   expires: expires,
          // });
          util.cookies.set(`agent_token`, res.data.token, {
            expires: expires,
          });
          util.cookies.set("expires_time", res.data.expires_time, {
            expires: expires,
          });
          const db = await this.$store.dispatch("admin/db/database", {
            user: true,
			isAgent: true
          });
          localStorage.setItem("agent_unique_auth", res.data.unique_auth);
          db.set("agent_user_info", res.data.user_info).write();
          util.makeMenu(Setting.routePreAgent, res.data.menus);
          const menuSider = res.data.menus;
          this.$store.commit("admin/menus/getAgentMenusNav", menuSider);
          // let headerSider = getHeaderSider(res.data.menus);
          // this.$store.commit("admin/menu/setHeader", headerSider);
          let toPath = this.getChilden(res.data.menus);
          // 获取侧边栏菜单
          //设置首页path
          this.$store.commit("admin/menus/setIndexPath", toPath);
          // 记录用户信息
          this.$store.dispatch("admin/user/setAgent", {
            name: res.data.user_info.account,
            avatar: res.data.user_info.head_pic,
            access: res.data.unique_auth,
            logo: res.data.logo,
            logoSmall: res.data.logo_square,
            version: res.data.version,
            newOrderAudioLink: res.data.newOrderAudioLink,
          });
          this.$nextTick(() => {
            window.open(location.origin + "/agent/home/", "_blank");
          });
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    changeMenu(row, name) {
      switch (name) {
        case "1":
          this.lookStore(row.id);
          break;
        case "2":
          this.del(row, "删除该区域", name);
          break;
        default:
      }
    },
    onchangeIsAlone(row) {
      putRegionSetAlone(row.id, row.is_alone)
        .then((res) => {
          this.$Message.success(res.msg);
          // this.getList();
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
    reset() {
      this.regionFrom.page = 1;
      this.regionFrom.is_alone = "";
      this.regionFrom.keyword = "";
      this.regionFrom.agent_admin = "";
      this.getList();
    },
    searchs() {
      this.regionFrom.page = 1;
      this.getList();
    },
    // 区域列表
    getList() {
      this.loading = true;
      this.regionFrom.pid = 0;
      getRegionList(this.regionFrom)
        .then((res) => {
          let data = res.data;
          this.list = data.list;
          this.total = data.count;
          this.loading = false;
        })
        .catch((err) => {
          this.loading = false;
          this.$Message.error(err.msg);
        });
    },
    loadChildrenMethod({ row }) {
      return new Promise((resolve, reject) => {
        this.regionFrom.pid = row.id;
        getRegionList(this.regionFrom).then((res) => {
          let arr = res.data.list;
          resolve(arr);
        });
      });
    },
    pageChange(index) {
      this.regionFrom.page = index;
      this.getList();
    },
    //关闭门店弹窗
    cancelStore() {
      this.storeModals = false;
    },
    lookStore(id) {
      this.regionId = id;
      this.storeModals = true;
    },
    // 添加
    add() {
      this.$router.push({ path: this.roterPre + "/store/region/create" });
    },
    //修改
    edit(id) {
      this.$router.push({ path: this.roterPre + "/store/region/create/" + id });
    },
    // 删除
    del(row, tit, num) {
      let delfromData = {
        title: tit,
        num: num,
        url: `region/agent/${row.id}`,
        method: "DELETE",
        ids: "",
      };
      this.$modalSure(delfromData)
        .then((res) => {
          this.$Message.success(res.msg);
          this.list.splice(num, 1);
          if (!this.list.length) {
            this.regionFrom.page =
              this.regionFrom.page == 1 ? 1 : this.regionFrom.page - 1;
          }
          this.getList();
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
  },
};
</script>

<style scoped lang="stylus">
/deep/.vxe-cell--title {
	font-size: 12px
}
/deep/.vxe-table--render-default .vxe-tree-cell{
	padding-left: 0;
}
/deep/.vxe-table--render-default .vxe-tree--node-btn{
	margin-left: -16px;
}
.input-add {
	width: 250px;
	margin-right:14px;
}
</style>
