<template>
  <div class="order-user">
    <div class="sel-user">
      <div class="avatar">
        <img :src="selectData.avatar || require('@/assets/images/tourist.png')" alt="头像" />
      </div>
      <div class="item-right">
        <div class="user">
          <div>{{ selectData.uid ? selectData.nickname : '游客' }}</div>
        </div>
        <div class="money" v-if="selectData.uid">
          <div>
            <span class="pr20" v-if="selectData.phone">{{
              selectData.phone
            }}</span
            >余额 <span class="num">{{ selectData.now_money || 0 }}</span>
          </div>
          <div>
            积分 <span class="num">{{ selectData.integral || 0 }}</span>
          </div>
        </div>
      </div>
    </div>
    <div class="cart-num">
      <div class="cart-num-left">
        <span>共</span>
        <span class="num">{{ total_num }}</span>
        <span>件商品</span>
      </div>
    </div>
    <div class="goods-list">
      <Table
        :columns="columns"
        ref="selection"
        :border="false"
        :data="writeOffData"
        :loading="loading"
        no-data-text="暂无数据"
        @on-selection-change="selectOne"
        no-filtered-data-text="暂无筛选结果"
      >
        <template slot-scope="{ row }" slot="image">
          <div class="product-data">
            <img class="image" :src="row.cart_info.productInfo.image" />
            <div class="name line2">
              <span class="is-gift" v-if="row.is_gift">赠品</span>
              {{ row.cart_info.productInfo.store_name }}
            </div>
          </div>
        </template>
        <template slot-scope="{ row }" slot="value">
          <div>{{ row.cart_info.productInfo.attrInfo.suk }}</div>
        </template>
        <template slot-scope="{ row }" slot="sellPrice">
          <div>
            {{
              row.cart_info.productInfo.attrInfo
                ? row.cart_info.productInfo.attrInfo.price
                : row.cart_info.productInfo.price
            }}
          </div>
        </template>
        <template slot-scope="{ row }" slot="price">
          <div>{{ row.cart_info.truePrice }}</div>
        </template>
        <template slot-scope="{ row }" slot="writeOff">
          <div v-if="row.is_gift">-</div>
          <div v-else-if="row.is_writeoff !== null">
            <div v-if="row.is_writeoff">已核销</div>
            <div
              v-else-if="row.writeoffed_num"
              style="color: #1890ff;"
            >
              已核销 {{ row.writeoffed_num }} {{row.cart_info.productInfo.unit_name || '件'}}
            </div>
            <div v-else style="color: #F5222D;">待核销</div>
          </div>
        </template>
        <template slot-scope="{ row }" slot="cartNum">
          <div v-if="row.is_gift">-</div>
          <div v-else>{{ row.write_times }}</div>
        </template>
        <template slot-scope="{ row, index }" slot="surplus_num">
          <div class="acea-row row-middle">
            <div class="surplus-num">
              <div
                class="operation reduce"
                :class="{off: row.value <= 1}"
                @click="reduce(row, index)"
              >
                <Icon type="md-remove-circle" />
              </div>
              <InputNumber
                :max="row.write_surplus_times"
                :min="1"
                :readonly="row.write_surplus_times <= 1"
                :precision="0"
                v-model="writeOffData[index].value"
              ></InputNumber>
              <div
                class="operation add"
                :class="{off: row.value >= row.write_surplus_times}"
                @click="add(row, index)"
              >
                <Icon type="md-add-circle" />
              </div>
            </div>
            <div v-if="row.product_type == 6" class="relative fs-14 ml-20 pointer text-wlll-1890FF" @click="serviceTap(row)">
              <div class="badge">{{row.unservice_num}}</div>
              待服务
            </div>
          </div>
        </template>
      </Table>
    </div>
    <reservation ref="reservation" @submitSuccess="submitSuccess"></reservation>
  </div>
</template>

<script>
import goodsList from "@/pages/hang/components/goodsList";
import reservation from "./reservation.vue";
import { putWriteUpdate, writeCartList } from "@api/order";

export default {
  name: "userOrder",
  props: ["selectData", "orderNumId"],
  components: { goodsList, reservation },
  data() {
    return {
      writeOffData: [],
      writeOffItem: [],
      columns: [
        {
          type: "selection",
          width: 50,
          align: "center",
        },
        {
          title: "商品",
          slot: "image",
          align: "left",
          minWidth: 150,
        },
        {
          title: "规格",
          slot: "value",
          align: "left",
          minWidth: 90,
        },
        {
          title: "商品售价",
          slot: "sellPrice",
          align: "left",
          minWidth: 60,
        },
        {
          title: "商品优惠价",
          slot: "price",
          align: "left",
          minWidth: 60,
        },
        {
          title: "状态",
          slot: "writeOff",
          align: "left",
          minWidth: 70,
        },
        {
          title: "总数",
          slot: "cartNum",
          align: "left",
          minWidth: 30,
        },
        {
          title: "待核销数量",
          key: "write_surplus_times",
          slot: "surplus_num",
          width: 250,
        },
      ],
      selectDataList: [],
      loading: false,
      give_integral_img: require("@/assets/images/give_integral.png"),
      give_coupon_img: require("@/assets/images/give_coupon.png"),
      total_num: 0,
    };
  },
  watch: {
    selectData: {
      handler: function(newV, oldV) {
        if (newV) {
          let data = {
            oid: newV.id,
          };
          if (newV.id) this.getWriteOff(data);
        }
      },
      deep: true,
    },
  },
  mounted() {
    let data = {
      oid: this.selectData.id,
    };
    if (this.selectData.id) this.getWriteOff(data);
  },
  methods: {
	submitSuccess(){
		let data = {
		  oid: this.selectData.id,
		};
		this.getWriteOff(data);
	},
	serviceTap(row){
		if(row.unservice_num == 0) return
		this.$refs.reservation.modals = true;
		this.$refs.reservation.reservationOrder(this.selectData.id);
	},
    // 减核销数量
    reduce(row, index) {
      if (row.value <= 1) {
        return;
      }
      this.writeOffData[index].value--;
    },
    // 加
    add(row, index) {
      if (row.value >= row.write_surplus_times) {
        return;
      }
      this.writeOffData[index].value++;
    },
    getVerifyData() {
      if (!this.selectDataList.length)
        return this.$Message.error("请选择要核销的商品");
      let cartIds = [];
      this.selectDataList.forEach((v) => {
        cartIds.push({
          cart_id: v.cart_id,
          cart_num: v.surplus_num,
        });
      });
    },
    remarks() {
      this.$emit("remarks");
    },
    cancel() {
      this.$refs.selection.selectAll(false);
    },
    // 选择核销商品
    selectOne(data) {
      const ids = data.map((item) => {
        return item.id;
      });
      this.writeOffData.forEach((item) => {
        item._checked = ids.includes(item.id);
      });
      this.selectDataList = this.writeOffData.filter((item) => {
        return item._checked;
      });
      this.$emit('selectData', this.selectDataList);
    },
    // 核销列表
    getWriteOff(data) {
      writeCartList(data)
        .then((res) => {
          const cart_info = res.data.cart_info || [];
          const createCartInfoItem = (image, store_name) => {
            return {
              is_gift: 1,
              write_surplus_times: 0,
              cart_info: {
                productInfo: {
                  image,
                  store_name,
                  attrInfo: {
                    suk: '-',
                    price: '-',
                  },
                },
                truePrice: '-',
              },
            };
          };
          this.total_num = cart_info.length;
          if (this.selectData.give_integral) {
            cart_info.push(createCartInfoItem(this.give_integral_img, `赠送${this.selectData.give_integral}积分`));
          }
          this.selectData.give_coupon.forEach((item) => {
            cart_info.push(createCartInfoItem(this.give_coupon_img, item.coupon_title));
          });
          this.writeOffData = cart_info.map((item) => {
            return {
              ...item,
              value: item.write_surplus_times ? 1 : 0,
              _disabled: item.is_writeoff == 1 || item.is_gift == 1,
              _checked: false,
            };
          });
        })
        .catch((err) => {
          this.$Message.error(err.msg);
        });
    },
  },
};
</script>

<style lang="stylus" scoped>
.order-user {
  height: 100%;
}

.sel-user {
  display: flex;
  align-items center
  background-color rgba(255, 119, 0, 0.05)
  padding: 18px;
  border-radius: 10px;

  .avatar {
    width: 50px;
    height: 50px;
    margin-right: 10px;

    img {
      width: 100%;
      height: 100%;
      border-radius 50%
    }
  }

  .item-right {
    flex 1

    .user {
      font-size 18px
      font-weight: 600;
      color: rgba(0, 0, 0, 0.85);
    }

    .money {
      display: flex;
      align-items: flex-end;
      font-weight: 400;
      color: rgba(51, 51, 51, 0.85);
      font-size 12px

      .num {
        font-weight: 600;
        color: #F5222D;
        font-size 17px
        padding-right: 20px;
      }

      .pr20 {
        padding-right: 20px;
      }
    }
  }
}

.cart-num {
  display flex
  justify-content space-between
  font-weight: 500;
  align-items: flex-end;
  padding: 27px 10px 20px;

  .cart-num-left {
    color: #303133;
    font-size 16px;

    .num {
      color: #FF7700;
    }
  }

  .money {
    color: #F5222D;
    font-size 24px
    font-weight bold
  }
}

.goods-list {

  /deep/ table {
    width: 100% !important;
  }

  /deep/ .ivu-table {
    border 1px solid #f2f2f2;
    border-bottom: none;
  }
}


.product-data {
  display: flex;
  align-items: center;
  padding-right: 10px;
}

.product-data .name {
  line-height: 1.4;
  text-align: left;
  margin-left: 5px;
  .is-gift {
    font-size: 12px;
    border: 1px solid #f5222d;
    background: #f5222d;
    color: #fff;
    padding: 0px 4px;
    border-radius: 3px;
  }
}

.product-data .image {
  width: 50px !important;
  height: 50px !important;
  margin-right 5px
  border-radius 5px
}

.surplus-num {
  display: flex;
  align-items center

  /deep/ .ivu-input-number {
    width: 50px;
    border none
  }

  /deep/ .ivu-input-number-input {
    text-align center
  }

  /deep/ .ivu-input-number-handler-wrap {
    display: none;
  }

  .operation {
    margin: 0 5px;
    font-size 28px
    color: #000;
  }

  .operation.off {
    color: #EEEEEE;
  }

  .reduce {
    color: #1890FF;
  }

  .add {
    color: #1890FF;
  }
}

.badge {
  position: absolute;
  top: -3px;
  right: -9px;
  min-width: 12px;
  height: 12px;
  border-radius: 6px;
  background: #FF7700;
  text-align: center;
  font-weight: 500;
  font-size: 9px;
  line-height: 12px;
  color: #FFFFFF;
}
</style>
