<template>
	<Drawer v-model="modals" :scrollable='true'>
		<div class="title acea-row row-middle">
			<div class="fs-16 text-wlll-303133 fw-500">预约详情</div>
			<div class="label ml-6 w-48 h-23 rd-2 text-wlll-2A7EFB acea-row row-center-wrapper">{{info.status_name}}</div>
		</div>
		<div class="conter">
			<div class="acea-row row-middle">
				<div class="w-3 h-15 bg-w111-1890FF"></div>
				<div class="fs-14 text-wlll-303133 ml10">预约信息</div>
			</div>
			<div class="acea-row row-middle mt-28 fs-14" v-if="info.cart_info">
				<div class="text-wlll-606266 w-84 text-right">预约服务：</div>
				<div class="flex-1 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.cart_info.productInfo.store_name}}</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24">
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">预约类型：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.reservation_type==2?'到店服务':'上门服务'}}</div>
				</div>
				<div class="acea-row row-middle fs-14" v-if="info.cart_info">
					<div class="text-wlll-606266 w-84 text-right">服务规格：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.cart_info.productInfo.attrInfo.suk}}</div>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24">
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">联系人：</div>
					<Input v-model="info.reservation_name" :disabled='disabled' placeholder="请输入联系人" class="w-250 ml-6"></Input>
				</div>
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">联系电话：</div>
					<Input v-model="info.reservation_phone" :disabled='disabled' type="number" placeholder="请输入联系电话" class="w-250 ml-6"></Input>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24">
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">预约日期：</div>
					<DatePicker :transfer='true' v-model="info.reservation_time" :disabled='disabled' type="date" placeholder="选择预约日期" class="w-250 ml-6"/>
				</div>
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">预约时间：</div>
					<Select :transfer='true' v-model="info.reservation_time_id" :disabled='disabled' placeholder="请选择预约时间" class="w-250 ml-6" clearable>
						<Option :value ="item.id" v-for="(item,index) in reservationTime">{{item.show_time}}</Option>
					</Select>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24" v-if="info.reservation_type == 3">
				<div class="acea-row row-middle fs-14 flex-1">
					<div class="text-wlll-606266 w-84 text-right">上门地址：</div>
					<Cascader :transfer='true' v-model="info.reservation_address_city_id" :disabled='disabled' :data="addresData" :load-data="loadData" @on-change="addchack" class="flex-1 ml-6"></Cascader>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24" v-if="info.reservation_type == 3">
				<div class="acea-row row-middle fs-14 flex-1">
					<div class="text-wlll-606266 w-84 text-right">详细地址：</div>
					<Input v-model="reservationAddress" :disabled='disabled' placeholder="请输入详细地址" class="flex-1 ml-6"></Input>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24">
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">服务人员：</div>
					<Select :transfer='true' v-model="info.service_staff_id" :disabled='info.status!=0' placeholder="请选择" class="w-250 ml-6" clearable>
						<Option :value ="item.value" v-for="(item,index) in staffList">{{item.label}}</Option>
					</Select>
				</div>
			</div>
			<div class="acea-row mt-28 fs-14" v-if="isShow && info.reservation_info.length">
				<div class="text-wlll-606266 w-84 text-right pt-5">{{info.custom_form_title}}信息：</div>
				<div class="acea-row flex-1 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 pb-24">
					<div v-for="(item,index) in info.reservation_info" :key="index">
						<div class="mr-48 mt-24" v-if="item.name === 'dateranges'">
							{{ item.titleConfig.value }}：{{ item.value[0]+'/'+item.value[1] }}
						</div>
						<div class="acea-row mt-24" v-else-if="item.name === 'uploadPicture'">
							<div>图片：</div>
							<div class="acea-row flex-1" v-viewer>
								<div class="w-58 h-58 mr-8 mb5" v-for="(img, i) in item.value" :key="i">
									<img class="w-full h-full rd-4" :src="img"/>
								</div>
							</div>
						</div>
						<div class="mr-48 mt-24" v-else>
							{{ item.titleConfig.value }}：{{ item.value || "-" }}
						</div>
					</div>
				</div>
			</div>
			<div class="acea-row mt-28 fs-14" v-if="info.service_describe || info.service_images.length">
				<div class="text-wlll-606266 w-84 text-right pt-5">服务凭证：</div>
				<div class="flex-1 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 pb-24">
					<div class="mt-24">{{info.service_describe}}</div>
					<div class="acea-row mt-24">
						<div>图片：</div>
						<div class="acea-row flex-1" v-viewer>
							<div class="w-58 h-58 mr-8 mb5" v-for="(img, i) in info.service_images" :key="i">
								<img class="w-full h-full rd-4" :src="img"/>
							</div>
						</div>
					</div>
				</div>
			</div>
			<div class="acea-row row-middle mt-30 pt-30 border-dashed-top-1-EEEEEE">
				<div class="w-3 h-15 bg-w111-1890FF"></div>
				<div class="fs-14 text-wlll-303133 ml10">预约单信息</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24">
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">预约单号：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.order_id}}</div>
				</div>
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">订单号：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.store_order_id}}</div>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24" v-if="info.service_time || info.service_end_time">
				<div class="acea-row row-middle fs-14" v-if="info.service_time">
					<div class="text-wlll-606266 w-84 text-right">开始时间：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.service_time}}</div>
				</div>
				<div class="acea-row row-middle fs-14" v-if="info.service_end_time">
					<div class="text-wlll-606266 w-84 text-right">结束时间：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.service_end_time}}</div>
				</div>
			</div>
			<div class="acea-row row-between-wrapper mt-24" v-if="info.cart_info">
				<div class="acea-row row-middle fs-14">
					<div class="text-wlll-606266 w-84 text-right">实付款：</div>
					<div class="w-250 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.cart_info.truePrice}}</div>
				</div>
			</div>
			<div class="acea-row row-middle mt-28 fs-14" v-if="info.mark">
				<div class="text-wlll-606266 w-84 text-right">买家备注：</div>
				<div class="flex-1 h-36 lh-36 ml-6 border-1-DDDDDD bg-w111-F9F9F9 rd-4 px-6 text-wlll-303133 line1">{{info.mark}}</div>
			</div>
		</div>
		<div class="footer" v-if="info.status != -1 && info.status != 2">
			<div v-if="disabled">
				<div class="acea-row row-center-wrapper m-auto" v-if="info.status == 0">
					<div class="w-176 h-46 rd-30px bg-w111-F5F5F5 acea-row row-center-wrapper text-wlll-606266 fs-16 pointer" @click="cancelTap">取消预约</div>
					<div class="w-176 h-46 rd-30px bg-w111-F5F5F5 acea-row row-center-wrapper text-wlll-606266 fs-16 pointer ml-20" @click="disabled = false">修改预约</div>
					<div class="w-176 h-46 rd-30px bg-w111-1890FF acea-row row-center-wrapper text-wlll-FFFFFF fs-16 pointer ml-20" @click="serviceStart">开始服务</div>
				</div>
				<div class="acea-row row-center-wrapper m-auto" v-if="info.status == 1">
					<div class="w-176 h-46 rd-30px bg-w111-1890FF acea-row row-center-wrapper text-wlll-FFFFFF fs-16 pointer ml-20" @click="writeTap">确认核销</div>
				</div>
			</div>
			<div class="acea-row row-center-wrapper m-auto" v-else>
				<div class="w-176 h-46 rd-30px bg-w111-F5F5F5 acea-row row-center-wrapper text-wlll-606266 fs-16 pointer" @click="disabled = true">取消</div>
				<div class="w-176 h-46 rd-30px bg-w111-1890FF acea-row row-center-wrapper text-wlll-FFFFFF fs-16 pointer ml-20" @click="editTap">确定</div>
			</div>
		</div>
	</Drawer>	
</template>

<script>
	import { getOrderDetail, getReservationTime, cityApi, postOrderUpdate, postOrderService } from "@/api/reservation";
	export default {
		name: 'orderDetails',
		props: {
			staffList: {
			  type: Array,
			  default: () => []
			}
		},
		data(){
			return{
				modals:false,
				info:{},
				isShow: 0,
				disabled:true,
				reservationTime:[],
				addresData:[],
				reservationAddress:'', //上门详细地址
				regionAddress:'', //上门地址
			}
		},
		mounted(){},
		methods:{
			writeTap(){
				this.$emit('writeTap', {id:this.info.id});
			},
			serviceStart(){
				if(!this.info.service_staff_id){
					return this.$Message.error('请选择服务人员');
				}
				let data = {
					status:1,
					service_staff_id:this.info.service_staff_id
				}
				postOrderService(this.info.id,data).then(res=>{
					this.$Message.success(res.msg);
					this.orderDetail(this.info.id);
					this.$emit('submitSuccess');
				}).catch(err=>{
					this.$Message.error(err.msg);
				})
			},
			cancelTap() {
			  this.$emit('cancelTap', {id:this.info.id});
			},
			reservationTimeTap(id){
				getReservationTime(id).then(res=>{
					this.reservationTime = res.data;
				}).catch(err=>{
					this.$Message.error(err.msg);
				})
			},
			addchack(e,selectedData){
				this.info.reservation_address_city_id = e;
				this.regionAddress = (selectedData.map(o => o.label)).join("/");
			},
			// 省市区数据
			cityInfo(data){
			    cityApi(data).then(res=>{
			        this.addresData = res.data
			    })
			},
			loadData(item, callback) {
			    item.loading = true;
			    cityApi({pid:item.value}).then(res=>{
			        item.children = res.data;
			        item.loading = false;
			        callback();
			    });
			},
			editTap(){
				if(!this.info.reservation_phone){
					return this.$Message.error('请输入联系电话')
				}
				if(!/^1(3|4|5|7|8|9|6)\d{9}$/.test(this.info.reservation_phone)){
					return this.$Message.error('请输入正确的联系电话');
				}
				if(!this.info.reservation_time){
					return this.$Message.error('请选择预约日期')
				}
				if(!this.info.reservation_time_id){
					return this.$Message.error('请选择预约时间')
				}
				if(this.info.reservation_type==3){
					if(!this.info.reservation_address_city_id.length){
						return this.$Message.error('请选择省市区')
					}
					if(!this.reservationAddress){
						return this.$Message.error('请输入上门地址')
					}
				}
				let address = this.regionAddress+'/'+this.reservationAddress;
				let data = {
					reservation_name:this.info.reservation_name,
					reservation_phone:this.info.reservation_phone,
					reservation_time:this.info.reservation_time,
					reservation_time_id:this.info.reservation_time_id,
					reservation_address:address
				}
				postOrderUpdate(this.info.id,data).then(res=>{
					this.$Message.success(res.msg);
					this.disabled = true;
					this.$emit('submitSuccess')
				})
			},
			orderDetail(id){
				this.reservationTimeTap(id);
				this.cityInfo({ pid: 0 });
				getOrderDetail(id).then(res=>{
					this.info = res.data;
					let address = res.data.reservation_address.split(" ");
					this.reservationAddress = address[address.length-1];
					address.pop();
					this.regionAddress = address.join('/');
					let reservationInfo = this.info.reservation_info;
					if (reservationInfo.length) {
					  reservationInfo.forEach((item) => {
						  if (item.value) {
						    return (this.isShow = 1)
						  }
					  })
					}
					this.$nextTick(function(){
						this.modals = true;
					})
				}).catch(err=>{
					this.$Message.error(err.msg);
				})
			}
		}
	}
</script>

<style scoped lang="less">
	/deep/.ivu-drawer-body{
		padding: 0;
	}
	/deep/.ivu-drawer{
		width: 753px !important;
	}
	.title {
		margin-top: 12px;
		padding:  0 0 11px 25px;
		border-bottom: 1px solid #eee;
		.label{
			background: rgba(42,126,251,0.08);
		}
	}
	.conter{
		padding: 24px 24px 120px 28px;
	}
	/deep/.ivu-input{
		border-radius: 4px !important;
		height: 36px !important;
		line-height: 36px !important;
		padding-top: 0;
		padding-bottom: 0;
	}
	/deep/.ivu-select-selection{
		height: 36px !important;
		border-radius: 4px !important;
	}
	/deep/.ivu-select-single .ivu-select-selection .ivu-select-placeholder,
	/deep/.ivu-select-single .ivu-select-selection .ivu-select-selected-value{
		height: 36px !important;
		line-height: 36px !important;
	}
	/deep/.ivu-select-disabled .ivu-select-selection{
		background-color: #F9F9F9;
		color: #303133;
	}
	/deep/.ivu-input[disabled], /deep/fieldset[disabled] .ivu-input{
		background-color: #F9F9F9;
		color: #303133;
	}
	.footer{
		display: flex;
		justify-content: center;
		align-items: center;
		padding: 22px 24px;
		background: #FFFFFF;
		box-shadow: 0 -1px 11px 0 rgba(0,0,0,0.06);
		bottom: 0;
		width: 753px;
		position: fixed;
	}
</style>