(global["webpackJsonp"]=global["webpackJsonp"]||[]).push([["components/recommend/index"],{"07b8":function(t,n,e){"use strict";(function(t){var a=e("47a9");Object.defineProperty(n,"__esModule",{value:!0}),n.default=void 0;var c=e("8f59"),o=e("4bab"),u=a(e("cef6")),i={props:{hostProduct:{type:Array,default:function(){return[]}},title:{type:String,default:"猜你喜欢"}},components:{waterfallsFlow:function(){e.e("components/WaterfallsFlow/WaterfallsFlow").then(function(){return resolve(e("4975"))}.bind(null,e)).catch(e.oe)}},mixins:[u.default],computed:(0,c.mapGetters)(["uid"]),methods:{goDetail:function(n){(0,o.goShopDetail)(n,this.uid).catch((function(e){t.navigateTo({url:"/pages/goods_details/index?id=".concat(n.id)})}))}}};n.default=i}).call(this,e("df3c")["default"])},"29a6":function(t,n,e){},6575:function(t,n,e){"use strict";var a=e("29a6"),c=e.n(a);c.a},"6af4":function(t,n,e){"use strict";e.r(n);var a=e("ccab"),c=e("cee0");for(var o in c)["default"].indexOf(o)<0&&function(t){e.d(n,t,(function(){return c[t]}))}(o);e("6575");var u=e("828b"),i=Object(u["a"])(c["default"],a["b"],a["c"],!1,null,"9688223c",null,!1,a["a"],void 0);n["default"]=i.exports},ccab:function(t,n,e){"use strict";e.d(n,"b",(function(){return a})),e.d(n,"c",(function(){return c})),e.d(n,"a",(function(){}));var a=function(){var t=this.$createElement;this._self._c},c=[]},cee0:function(t,n,e){"use strict";e.r(n);var a=e("07b8"),c=e.n(a);for(var o in a)["default"].indexOf(o)<0&&function(t){e.d(n,t,(function(){return a[t]}))}(o);n["default"]=c.a}}]);
;(global["webpackJsonp"] = global["webpackJsonp"] || []).push([
    'components/recommend/index-create-component',
    {
        'components/recommend/index-create-component':(function(module, exports, __webpack_require__){
            __webpack_require__('df3c')['createComponent'](__webpack_require__("6af4"))
        })
    },
    [['components/recommend/index-create-component']]
]);
