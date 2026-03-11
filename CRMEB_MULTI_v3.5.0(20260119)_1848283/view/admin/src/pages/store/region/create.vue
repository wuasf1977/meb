<template>
	<div>
		<div class="i-layout-page-header">
		  <PageHeader class="product_tabs" hidden-breadcrumb>
		    <div slot="title" class="acea-row row-middle">
		      <router-link :to="{ path: `${routerPre}/store/region/list` }">
		        <div class="font-sm after-line">
		          <span class="iconfont iconfanhui"></span>
		          <span class="pl10">返回</span>
		        </div>
		      </router-link>
		      <span v-text="$route.params.id ? '编辑区域' : '添加区域'" class="mr20 ml16"></span>
		    </div>
		  </PageHeader>
		</div>
		<Card :bordered="false" dis-hover :padding="16" class="ivu-mt mb-100">
			<Tabs v-model="currentTab">
				<TabPane :label="'基础信息'" name="1" />
				<TabPane :label="'添加门店'" name="2" />
			</Tabs>
			<Form ref="formItem" :model="formItem" :label-width="labelWidth" :label-position="labelPosition" :rules="ruleValidate" @submit.native.prevent>
				<Row type="flex" :gutter="24" class="mt20" v-show="currentTab == 1">
					<Col span="24">
						<FormItem label="上级区域：" prop="supRegion" label-for="supRegion" required>
						  <Cascader
						      :data="regionList"
						      placeholder="请选择上级区域"
							  change-on-select
						      v-model="formItem.pid"
							  @on-change="changeRegion"
							  class="inputW"
						  ></Cascader>
						</FormItem>
					</Col>
					<Col span="24">
					    <FormItem label="区域名称：" prop="name" label-for="name">
					        <Input v-model="formItem.name"  maxlength="20" show-word-limit  placeholder="请输入区域名称" class="inputW"/>
					    </FormItem>
					</Col>
					<Col span="24">
					    <FormItem label="选择用户：" prop="image" label-for="image">
							<div class="picBox" @click="customer">
							  <div class="pictrue" v-if="formItem.image">
							    <img v-lazy="formItem.image" />
							  </div>
							  <div class="upLoad acea-row row-center-wrapper" v-else>
							    <Icon type="ios-camera-outline" size="26" />
							  </div>
							</div>
							<div class="tips">在选定商城用户后，该区域管理员能够在移动端的个人中心界面，看到区域统计的入口，进而查看区域统计数据。</div>
					    </FormItem>
					</Col>
					<Col span="24">
					    <FormItem label="管理员账号：" prop="account" label-for="account">
					        <Input v-model="formItem.account"  placeholder="请输入管理员账号" class="inputW"/>
					    </FormItem>
					</Col>
					<Col span="24">
					    <FormItem label="管理员密码：" prop="pwd" label-for="pwd">
					        <Input type="password" password v-model="formItem.pwd"  placeholder="请输入密码" class="inputW"/>
					    </FormItem>
					</Col>
					<Col span="24">
					    <FormItem label="确认密码：" prop="conf_pwd" label-for="conf_pwd">
					        <Input type="password" password v-model="formItem.conf_pwd"  placeholder="请输入确认密码" class="inputW"/>
					    </FormItem>
					</Col>
					<Col span="24">
					    <FormItem label="管理员手机号：" label-for="phone" prop="phone">
					        <Input v-model="formItem.phone"  placeholder="请输入管理员手机号" class="inputW"/>
					    </FormItem>
					</Col>
					<Col span="24" v-if="formItem.pid[0]==0 || !formItem.pid.length">
						<FormItem label="区域隔离：" label-for="is_alone" prop="is_alone">
							<Switch size="large" v-model="formItem.is_alone" :false-value="0" :true-value="1">
								<span slot="open" :true-value="1">开启</span>
								<span slot="close" :false-value="0">关闭</span>
							</Switch>
							<div class="tips">开启后，需于进店规则 > 用户定位处开启区域隔离推荐。当用户定位处于本区域设置的推荐地区时，系统会推荐区域内的最近门店，并且用户只能在本区域内切换门店。</div>
						</FormItem>
					</Col>
					<Col span="24" v-if="formItem.pid[0]==0 || !formItem.pid.length">
						<FormItem label="推荐地区：" label-for="region" prop="region">
							<LazyCascader
							        v-model="formItem.recommend_region"
							        class="inputW"
							        :props="props"
							        collapse-tags
							        clearable
							        :filterable="false"
							        size="small"
							/>
							<div class="tips">设置区域的推荐地区</div>
						</FormItem>
					</Col>
					<Col span="24">
						<FormItem label="排序：" label-for="sort" prop="sort">
							<InputNumber :min="0" v-model="formItem.sort" class="inputW"></InputNumber>
						</FormItem>
					</Col>
				</Row>
				<div class="ml15" v-show="currentTab == 2">
					<Button type="primary" @click="addStore">添加门店</Button>
					<Table
					    :columns="columns"
					    :data="storesList"
						class="ivu-mt"
						highlight-row
						no-userFrom-text="暂无数据"
						no-filtered-userFrom-text="暂无筛选结果"
					>
					  <template slot-scope="{ row }" slot="image">
						<viewer>
							<img class="w-36 h-36" :src="row.image" />
						</viewer>
					  </template>
					  <template slot-scope="{ row, index }" slot="action">
					    <a @click="delte(index)">删除</a>
					  </template>
					</Table>
				</div>
			</Form>
		</Card>
		<Card :bordered="false" dis-hover class="fixed-card" :style="{left: `${!menuCollapse?'236px':isMobile?'0':'60px'}`}">
		  <Form>
		    <FormItem>
		      <Button v-if="currentTab !== '1'" @click="upTab">上一步</Button>
		      <Button
			      type="primary"
		          class="ml10"
		          v-if="Number(currentTab) < 2"
		          @click="downTab('formItem')"
		      >下一步</Button
		      >
		      <Button
		          type="primary"
		          class="ml10"
		          @click="handleSubmit('formItem')"
		          v-if="id || (!id && currentTab == 2)"
		      >保存</Button>
		    </FormItem>
		  </Form>
		</Card>
		<Modal v-model="storeModals" title="门店列表" footerHide  scrollable width="900" @on-cancel="cancelStore">
		  <store-list ref="storelist" :region='-1' @getStoreId="getStoreId" v-if="storeModals"></store-list>
		</Modal>
		<Modal
		  v-model="customerShow"
		  scrollable
		  title="请选择商城用户"
		  width="900"
		>
		  <customerInfo
		    v-if="customerShow"
		    @imageObject="imageObject"
		  ></customerInfo>
		</Modal>
	</div>
</template>

<script>
	import { mapState,mapMutations } from "vuex";
	import Setting from "@/setting";
	import storeList from "@/components/storeList";
	import LazyCascader from '@/components/lazyCascader'
	import customerInfo from '@/components/customerInfo';
	import { cityData } from '@/api/setting';
	import { getRegionInfo, postRegion, getStoreResolveCity, getRegionCascader } from '@/api/store';
	import { brandCascader } from "@/api/product";
	const cacheAddress = {}
	export default{
		name: 'region',
		components: {
			storeList,
			LazyCascader,
			customerInfo
		},
		props: {},
		data () {
			let validateUpload = (rule, value, callback) => {
				if (!this.formItem.image) {
					callback(new Error('请选择用户'))
				} else {
					callback()
				}
			};
			let validateRegion = (rule, value, callback) => {
				if (!this.formItem.pid.length) {
					callback(new Error('请选择上级区域'))
				} else {
					callback()
				}
			};
			let validateAccount = (rule, value, callback) => {
				if (!/^[\dA-Za-z\u4e00-\u9fa5]{3,}$/.test(value)) {
					callback(new Error('管理员账号仅支持数字、字母、汉字组合且最小3位'))
				} else {
					callback()
				}
			};
			let validatePwd = (rule, value, callback) => {
				if (!/^[\dA-Za-z]{6,}$/.test(value)) {
					callback(new Error('管理员密码仅支持数字、字母组合且最小6位'))
				} else {
					callback()
				}
			};
			let validateConfPwd = (rule, value, callback) => {
				if (this.formItem.pwd !== value) {
					callback(new Error('确认密码与密码不一致'))
				} else {
					callback()
				}
			};
			let validatePhone = (rule, value, callback) => {
				if (!value) {
					return callback(new Error('请填写手机号'));
				} else if (!/^400[0-9]{7}|^1[3456789]\d{9}$|^0[0-9]{2,3}-[0-9]{7,8}/.test(value)) {
					callback(new Error('手机号格式不正确!'));
				} else {
					callback();
				}
			};
			return{
				routerPre: Setting.roterPre,
				id:0, //区域id
				currentTab:'1',
				formItem:{
					pid:[],
					name:'',
					image:'',
					uid:0,
					account:'',
					pwd:'',
					conf_pwd:'',
					phone:'',
					sort:0,
					is_alone:1,
					recommend_region:[], //推荐区域
					store_id:[]
				},
				recommend_region_id:[], // 禁止选择的区域
				recommend_region_id_all:[], //禁止选择的区域(包括父级)
				ruleValidate:{
					supRegion: [
						{ required: true, validator: validateRegion, trigger: 'change' }
					],
					name: [
						{ required: true, message: '请输入区域名称', trigger: 'blur' }
					],
					image: [
						{ required: true, validator: validateUpload, trigger: 'change' }
					],
					account: [
						{ required: true, validator: validateAccount, trigger: 'blur' }
					],
					pwd: [
						{ required: true, validator: validatePwd, trigger: 'blur' }
					],
					conf_pwd: [
						{ required: true, validator: validateConfPwd, trigger: 'blur' }
					],
					phone: [
						{ required: true, validator: validatePhone, trigger: 'blur' }
					],
					
				},
				columns: [
				  {
				    title: "ID",
				    key: "id",
				    width: 60,
				  },
				  {
				    title: "门店图片",
				    slot: "image",
				    minWidth: 80,
				  },
				  {
				    title: "门店分类",
				    key: "cate_name",
				    minWidth: 80,
				  },
				  {
				    title: "门店名称",
				    key: "name",
				    minWidth: 100,
				  },
				  {
				    title: "联系电话",
				    key: "phone",
				    minWidth: 90,
				  },
				  {
				    title: "门店地址",
				    key: "address",
				    ellipsis: true,
				    minWidth: 150,
				  },
				  {
				    title: "营业时间",
				    key: "day_time",
				    minWidth: 120,
				  },
				  {
				    title: "营业状态",
				    key: "status_name",
				    minWidth: 80,
				  },
				  {
				    title: "操作",
				    slot: "action",
				    width: 60,
				  }
				],
				storesList:[],
				storeModals: false,
				props: {
				    children: 'children',
				    label: 'label',
				    value: 'value',
				    multiple: true,
				    lazy: true,
				    lazyLoad: this.lazyLoad,
				    checkStrictly: true
				},
				regionList:[], //上级区域列表
				customerShow: false, //用户列表开关
			}
		},
		computed: {
			...mapState("admin/layout", ["isMobile","menuCollapse"]),
			labelWidth () {
				return this.isMobile ? undefined : 120;
			},
			labelPosition () {
				return this.isMobile ? 'top' : 'right';
			}
		},
		created(){
			this.id = this.$route.params.id || 0
			if(this.id){
				this.regionInfo();
			}
			this.storeResolveCity();
			this.regionCascader();
			
		},
		mounted(){
			this.setCopyrightShow({ value: false });
		},
		destroyed () {
		  this.setCopyrightShow({ value: true });
		},
		methods:{
			...mapMutations('admin/layout', [
			  'setCopyrightShow'
			]),
			changeRegion(e,selectedData){
				this.formItem.pid = e;
				this.$refs.formItem.validateField('supRegion');
			},
			regionCascader(){
				getRegionCascader().then(res=>{
					this.regionList = res.data
				}).catch(err=>{
					this.$Message.error(err.msg);
				})
			},
			customer() {
			  this.customerShow = true;
			},
			imageObject(e) {
			  this.customerShow = false;
			  this.formItem.uid = e.uid;
			  this.formItem.image = e.image;
			  this.$refs.formItem.validateField('image');
			},
			//对象数组去重；
			unique(arr) {
			  const res = new Map();
			  return arr.filter((arr) => !res.has(arr.id) && res.set(arr.id, 1));
			},
			lazyLoad(node, resolve) {
			    const p = cityData({pid:node,level:2})
			    cacheAddress[node] = () => p
			    p.then(res => {
			    	let result = res.data.map(item => {
					  item.disabled = this.recommend_region_id_all.some(j => j === item.id);
			    	  item.disabledOpen = this.recommend_region_id.some(j => j === item.id);
			    	  item.leaf = !item.hasOwnProperty('children') || item.disabledOpen;
			    	  return item;
			    	});
			        cacheAddress[node] = () => new Promise((resolve1) => {
			            setTimeout(() => resolve1(res), 300)
			        })
			        resolve(result)
			    }).catch(res => {
			        this.$message.error(res.message)
			    })
			},
			//删除门店
			delte(index){
			  this.storesList.splice(index, 1)
			},
			//添加门店
			addStore(){
			  this.storeModals = true;
			},
			//关闭门店弹窗
			cancelStore(){
			  this.storeModals = false;
			},
			getStoreId (data) {
			  this.storeModals = false;
			  let list = this.storesList.concat(data);
			  let uni = this.unique(list);
			  this.storesList = uni;
			},
			// 上一页；
			upTab() {
				this.currentTab = (Number(this.currentTab) - 1).toString();
			},
			// 下一页；
			downTab(name) {
			  this.$refs[name].validate((valid) => {
			    if (valid) {
			      this.currentTab = (Number(this.currentTab) + 1).toString();
			    }else{
			      this.$Message.error("请完善数据");
			    }
			  })
			},
			storeResolveCity(){
				getStoreResolveCity({
					region_id: this.id
				}).then(res=>{
					this.recommend_region_id = res.data.city;
					this.recommend_region_id_all = res.data.region;
				}).catch(err=>{
					this.$Message.error(err.msg);
				})
			},
			regionInfo(){
				getRegionInfo(this.id).then(res=>{
					this.formItem = res.data;
					this.formItem.uid = res.data.userInfo.uid;
					this.formItem.image = res.data.userInfo.avatar;
					this.storesList = res.data.stores;
				}).catch(err=>{
					this.$Message.error(err.msg);
				})
			},
			handleSubmit(name){
				this.$refs[name].validate((valid) => {
				  if (valid) {
					let storeId = []
					this.storesList.forEach(item=>{
					  storeId.push(item.id)
					})
					this.formItem.store_id = storeId;
				    postRegion(this.formItem,this.id)
				      .then((res) => {
				        this.$Message.success(res.msg);
				        this.$router.push({ path: this.routerPre + "/store/region/list" });
				      })
				      .catch((err) => {
				        this.$Message.error(err.msg);
				      });
				  } else {
				    this.$Message.error("请完善数据");
				  }
				});
			}
		}
	}
</script>

<style scoped lang="stylus">
	/deep/.lazy-cascader .lazy-cascader-input{
		padding:0 5px;
		line-height: 0;
		min-height: 32px;
	}
	/deep/.lazy-cascader .lazy-cascader-input > .lazy-cascader-placeholder{
		color: #ccc;
		font-size: 12px;
	}
	/deep/.lazy-cascader .lazy-cascader-input > .lazy-cascader-clear{
		line-height: 32px;
	}
	/deep/.ivu-tabs-nav .ivu-tabs-tab{
	  padding:4px 16px 20px !important;
	  font-weight: 500;
	}
	/deep/.el-input--suffix .el-input__inner{
		padding-left: 7px !important;
	}
	.tips {
	  display: inline-bolck;
	  font-size: 12px;
	  color: #999999;
	  line-height: 1.5;
	  margin-top: 10px;
	}
	.inputW{
		width: 400px;
	}
	.picBox {
	  display: inline-block;
	  cursor: pointer;
	
	  .upLoad {
	    width: 58px;
	    height: 58px;
	    line-height: 58px;
	    border: 1px dotted rgba(0, 0, 0, 0.1);
	    border-radius: 4px;
	    background: rgba(0, 0, 0, 0.02);
	  }
	
	  .pictrue {
	    width: 60px;
	    height: 60px;
	    border: 1px dotted rgba(0, 0, 0, 0.1);
	    margin-right: 10px;
	
	    img {
	      width: 100%;
	      height: 100%;
	    }
	  }
	
	  .iconfont {
	    color: #898989;
	  }
	}
	.fixed-card {
	    position: fixed;
	    right: 0;
	    bottom: 0;
	    left: 200px;
	    z-index: 45;
	    box-shadow: 0 -1px 2px rgb(240, 240, 240);
	
	    /deep/ .ivu-card-body {
	      padding: 15px 16px 14px;
	    }
	
	    .ivu-form-item {
	      margin-bottom: 0;
	    }
	
	    /deep/ .ivu-form-item-content {
	      margin-right: 124px;
	      text-align: center;
	    }
	
	    .ivu-btn {
	      height: 36px;
	      padding: 0 20px;
	    }
	}
</style>