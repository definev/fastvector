(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.tn(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.i(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.m8(b)
return new s(c,this)}:function(){if(s===null)s=A.m8(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.m8(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
mc(a,b,c,d){return{i:a,p:b,e:c,x:d}},
kE(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.ma==null){A.t3()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.b(A.nh("Return interceptor for "+A.K(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.jA
if(o==null)o=$.jA=A.kD(n)
p=q[o]}if(p!=null)return p
p=A.t8(a)
if(p!=null)return p
if(typeof a=="function")return B.av
s=Object.getPrototypeOf(a)
if(s==null)return B.a7
if(s===Object.prototype)return B.a7
if(typeof q=="function"){o=$.jA
if(o==null)o=$.jA=A.kD(n)
Object.defineProperty(q,o,{value:B.U,enumerable:false,writable:true,configurable:true})
return B.U}return B.U},
lp(a,b){if(a<0||a>4294967295)throw A.b(A.ac(a,0,4294967295,"length",null))
return J.mK(new Array(a),b)},
mJ(a,b){if(a<0||a>4294967295)throw A.b(A.ac(a,0,4294967295,"length",null))
return J.mK(new Array(a),b)},
lq(a,b){if(a<0)throw A.b(A.a0("Length must be a non-negative integer: "+a,null))
return A.i(new Array(a),b.i("t<0>"))},
mK(a,b){var s=A.i(a,b.i("t<0>"))
s.$flags=1
return s},
pe(a,b){var s=t.bP
return J.mv(s.a(a),s.a(b))},
mL(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
pf(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.mL(r))break;++b}return b},
pg(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.mL(q))break}return b},
aN(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.e4.prototype
return J.fx.prototype}if(typeof a=="string")return J.cD.prototype
if(a==null)return J.dc.prototype
if(typeof a=="boolean")return J.e3.prototype
if(Array.isArray(a))return J.t.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bF.prototype
if(typeof a=="symbol")return J.df.prototype
if(typeof a=="bigint")return J.de.prototype
return a}if(a instanceof A.f)return a
return J.kE(a)},
A(a){if(typeof a=="string")return J.cD.prototype
if(a==null)return a
if(Array.isArray(a))return J.t.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bF.prototype
if(typeof a=="symbol")return J.df.prototype
if(typeof a=="bigint")return J.de.prototype
return a}if(a instanceof A.f)return a
return J.kE(a)},
aH(a){if(a==null)return a
if(Array.isArray(a))return J.t.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bF.prototype
if(typeof a=="symbol")return J.df.prototype
if(typeof a=="bigint")return J.de.prototype
return a}if(a instanceof A.f)return a
return J.kE(a)},
t0(a){if(typeof a=="number")return J.dd.prototype
if(typeof a=="string")return J.cD.prototype
if(a==null)return a
if(!(a instanceof A.f))return J.dm.prototype
return a},
dL(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.bF.prototype
if(typeof a=="symbol")return J.df.prototype
if(typeof a=="bigint")return J.de.prototype
return a}if(a instanceof A.f)return a
return J.kE(a)},
n(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.aN(a).M(a,b)},
O(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.t7(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.A(a).h(a,b)},
oM(a,b,c){return J.aH(a).j(a,b,c)},
ms(a,b){return J.aH(a).k(a,b)},
oN(a,b){return J.aH(a).b_(a,b)},
oO(a,b,c){return J.dL(a).hg(a,b,c)},
oP(a,b,c){return J.dL(a).hh(a,b,c)},
oQ(a){return J.dL(a).hi(a)},
mt(a){return J.dL(a).hj(a)},
mu(a,b,c){return J.dL(a).cw(a,b,c)},
oR(a,b,c){return J.dL(a).hk(a,b,c)},
fi(a,b){return J.aH(a).cz(a,b)},
mv(a,b){return J.t0(a).az(a,b)},
oS(a,b){return J.A(a).ah(a,b)},
hx(a,b){return J.aH(a).aa(a,b)},
dO(a,b,c,d){return J.aH(a).aw(a,b,c,d)},
oT(a){return J.dL(a).gb6(a)},
lf(a){return J.aH(a).gZ(a)},
a4(a){return J.aN(a).ga1(a)},
cy(a){return J.A(a).gT(a)},
oU(a){return J.A(a).gac(a)},
bm(a){return J.aH(a).gG(a)},
mw(a){return J.aH(a).ga3(a)},
aa(a){return J.A(a).gl(a)},
oV(a){return J.aN(a).gad(a)},
hy(a){return J.aH(a).gak(a)},
oW(a,b){return J.aH(a).bG(a,b)},
oX(a,b){return J.A(a).sl(a,b)},
lg(a,b,c,d,e){return J.aH(a).R(a,b,c,d,e)},
lh(a,b){return J.aH(a).aQ(a,b)},
bn(a){return J.aN(a).C(a)},
fv:function fv(){},
e3:function e3(){},
dc:function dc(){},
e5:function e5(){},
c6:function c6(){},
fH:function fH(){},
dm:function dm(){},
bF:function bF(){},
de:function de(){},
df:function df(){},
t:function t(a){this.$ti=a},
fw:function fw(){},
hK:function hK(a){this.$ti=a},
cz:function cz(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dd:function dd(){},
e4:function e4(){},
fx:function fx(){},
cD:function cD(){}},A={lr:function lr(){},
fl(a,b,c){if(t.W.b(a))return new A.eL(a,b.i("@<0>").U(c).i("eL<1,2>"))
return new A.cA(a,b.i("@<0>").U(c).i("cA<1,2>"))},
mN(a){return new A.bp("Field '"+a+"' has been assigned during initialization.")},
pk(a){return new A.bp("Field '"+a+"' has not been initialized.")},
v(a){return new A.bp("Local '"+a+"' has not been initialized.")},
pj(a){return new A.bp("Field '"+a+"' has already been initialized.")},
fB(a){return new A.bp("Local '"+a+"' has already been initialized.")},
ak(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
ex(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
m7(a,b,c){return a},
mb(a){var s,r
for(s=$.aW.length,r=0;r<s;++r)if(a===$.aW[r])return!0
return!1},
iq(a,b,c,d){A.aJ(b,"start")
if(c!=null){A.aJ(c,"end")
if(b>c)A.k(A.ac(b,0,c,"start",null))}return new A.cM(a,b,c,d.i("cM<0>"))},
pr(a,b,c,d){if(t.W.b(a))return new A.dU(a,b,c.i("@<0>").U(d).i("dU<1,2>"))
return new A.cH(a,b,c.i("@<0>").U(d).i("cH<1,2>"))},
n2(a,b,c){var s="count"
if(t.W.b(a)){A.hz(b,s,t.S)
A.aJ(b,s)
return new A.d9(a,b,c.i("d9<0>"))}A.hz(b,s,t.S)
A.aJ(b,s)
return new A.bN(a,b,c.i("bN<0>"))},
af(){return new A.bO("No element")},
e2(){return new A.bO("Too many elements")},
mI(){return new A.bO("Too few elements")},
fO(a,b,c,d,e){if(c-b<=32)A.pP(a,b,c,d,e)
else A.pO(a,b,c,d,e)},
pP(a,b,c,d,e){var s,r,q,p,o,n
for(s=b+1,r=J.A(a);s<=c;++s){q=r.h(a,s)
p=s
for(;;){if(p>b){o=d.$2(r.h(a,p-1),q)
if(typeof o!=="number")return o.ai()
o=o>0}else o=!1
if(!o)break
n=p-1
r.j(a,p,r.h(a,n))
p=n}r.j(a,p,q)}},
pO(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j=B.b.P(a5-a4+1,6),i=a4+j,h=a5-j,g=B.b.P(a4+a5,2),f=g-j,e=g+j,d=J.A(a3),c=d.h(a3,i),b=d.h(a3,f),a=d.h(a3,g),a0=d.h(a3,e),a1=d.h(a3,h),a2=a6.$2(c,b)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=b
b=c
c=s}a2=a6.$2(a0,a1)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a1
a1=a0
a0=s}a2=a6.$2(c,a)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a
a=c
c=s}a2=a6.$2(b,a)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a
a=b
b=s}a2=a6.$2(c,a0)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a0
a0=c
c=s}a2=a6.$2(a,a0)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a0
a0=a
a=s}a2=a6.$2(b,a1)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a1
a1=b
b=s}a2=a6.$2(b,a)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a
a=b
b=s}a2=a6.$2(a0,a1)
if(typeof a2!=="number")return a2.ai()
if(a2>0){s=a1
a1=a0
a0=s}d.j(a3,i,c)
d.j(a3,g,a)
d.j(a3,h,a1)
d.j(a3,f,d.h(a3,a4))
d.j(a3,e,d.h(a3,a5))
r=a4+1
q=a5-1
p=J.n(a6.$2(b,a0),0)
if(p)for(o=r;o<=q;++o){n=d.h(a3,o)
m=a6.$2(n,b)
if(m===0)continue
if(m<0){if(o!==r){d.j(a3,o,d.h(a3,r))
d.j(a3,r,n)}++r}else for(;;){m=a6.$2(d.h(a3,q),b)
if(m>0){--q
continue}else{l=q-1
if(m<0){d.j(a3,o,d.h(a3,r))
k=r+1
d.j(a3,r,d.h(a3,q))
d.j(a3,q,n)
q=l
r=k
break}else{d.j(a3,o,d.h(a3,q))
d.j(a3,q,n)
q=l
break}}}}else for(o=r;o<=q;++o){n=d.h(a3,o)
if(a6.$2(n,b)<0){if(o!==r){d.j(a3,o,d.h(a3,r))
d.j(a3,r,n)}++r}else if(a6.$2(n,a0)>0)for(;;)if(a6.$2(d.h(a3,q),a0)>0){--q
if(q<o)break
continue}else{l=q-1
if(a6.$2(d.h(a3,q),b)<0){d.j(a3,o,d.h(a3,r))
k=r+1
d.j(a3,r,d.h(a3,q))
d.j(a3,q,n)
r=k}else{d.j(a3,o,d.h(a3,q))
d.j(a3,q,n)}q=l
break}}a2=r-1
d.j(a3,a4,d.h(a3,a2))
d.j(a3,a2,b)
a2=q+1
d.j(a3,a5,d.h(a3,a2))
d.j(a3,a2,a0)
A.fO(a3,a4,r-2,a6,a7)
A.fO(a3,q+2,a5,a6,a7)
if(p)return
if(r<i&&q>h){while(J.n(a6.$2(d.h(a3,r),b),0))++r
while(J.n(a6.$2(d.h(a3,q),a0),0))--q
for(o=r;o<=q;++o){n=d.h(a3,o)
if(a6.$2(n,b)===0){if(o!==r){d.j(a3,o,d.h(a3,r))
d.j(a3,r,n)}++r}else if(a6.$2(n,a0)===0)for(;;)if(a6.$2(d.h(a3,q),a0)===0){--q
if(q<o)break
continue}else{l=q-1
if(a6.$2(d.h(a3,q),b)<0){d.j(a3,o,d.h(a3,r))
k=r+1
d.j(a3,r,d.h(a3,q))
d.j(a3,q,n)
r=k}else{d.j(a3,o,d.h(a3,q))
d.j(a3,q,n)}q=l
break}}A.fO(a3,r,q,a6,a7)}else A.fO(a3,r,q,a6,a7)},
iI:function iI(a){this.a=0
this.b=a},
ch:function ch(){},
dQ:function dQ(a,b){this.a=a
this.$ti=b},
cA:function cA(a,b){this.a=a
this.$ti=b},
eL:function eL(a,b){this.a=a
this.$ti=b},
eI:function eI(){},
bB:function bB(a,b){this.a=a
this.$ti=b},
bC:function bC(a,b){this.a=a
this.$ti=b},
hD:function hD(a,b){this.a=a
this.b=b},
hC:function hC(a){this.a=a},
hE:function hE(a,b){this.a=a
this.b=b},
bp:function bp(a){this.a=a},
kP:function kP(){},
ij:function ij(){},
y:function y(){},
an:function an(){},
cM:function cM(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bG:function bG(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cH:function cH(a,b,c){this.a=a
this.b=b
this.$ti=c},
dU:function dU(a,b,c){this.a=a
this.b=b
this.$ti=c},
e8:function e8(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
au:function au(a,b,c){this.a=a
this.b=b
this.$ti=c},
eB:function eB(a,b,c){this.a=a
this.b=b
this.$ti=c},
eC:function eC(a,b,c){this.a=a
this.b=b
this.$ti=c},
bN:function bN(a,b,c){this.a=a
this.b=b
this.$ti=c},
d9:function d9(a,b,c){this.a=a
this.b=b
this.$ti=c},
eu:function eu(a,b,c){this.a=a
this.b=b
this.$ti=c},
dV:function dV(a){this.$ti=a},
dW:function dW(a){this.$ti=a},
eD:function eD(a,b){this.a=a
this.$ti=b},
eE:function eE(a,b){this.a=a
this.$ti=b},
a1:function a1(){},
ff:function ff(){},
fq(){throw A.b(A.bT("Cannot modify unmodifiable Map"))},
p6(){throw A.b(A.bT("Cannot modify constant Set"))},
ol(a){var s=A.ok(a)
if(s!=null)return s
return"minified:"+a},
t7(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.dX.b(a)},
K(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.bn(a)
return s},
en(a){var s,r=$.mU
if(r==null)r=$.mU=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
pB(a){var s,r=$.mV
if(r==null)r=$.mV=new WeakMap()
s=r.get(a)
if(s==null){if(typeof a!="object"&&typeof a!="function")return 0
s=Math.random()*0x3fffffff|0
r.set(a,s)}return s},
lB(a,b){var s,r,q,p,o,n=null,m=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(m==null)return n
if(3>=m.length)return A.a(m,3)
s=m[3]
if(b==null){if(s!=null)return parseInt(a,10)
if(m[2]!=null)return parseInt(a,16)
return n}if(b<2||b>36)throw A.b(A.ac(b,2,36,"radix",n))
if(b===10&&s!=null)return parseInt(a,10)
if(b<10||s==null){r=b<=10?47+b:86+b
q=m[1]
for(p=q.length,o=0;o<p;++o)if((q.charCodeAt(o)|32)>r)return n}return parseInt(a,b)},
i5(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.v.l3(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
fI(a){var s,r,q,p
if(a instanceof A.f)return A.aG(A.aO(a),null)
s=J.aN(a)
if(s===B.at||s===B.aw||t.cx.b(a)){r=B.X(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aG(A.aO(a),null)},
mW(a){var s,r,q
if(a==null||typeof a=="number"||A.bg(a))return J.bn(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.c4)return a.C(0)
if(a instanceof A.N)return a.h0(!0)
s=$.oK()
for(r=0;r<1;++r){q=s[r].l5(a)
if(q!=null)return q}return"Instance of '"+A.fI(a)+"'"},
py(){return Date.now()},
pA(){var s,r
if($.i6!==0)return
$.i6=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.i6=1e6
$.lC=new A.i4(r)},
pC(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
eo(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.b.K(s,10)|55296)>>>0,s&1023|56320)}throw A.b(A.ac(a,0,1114111,null,null))},
pz(a){var s=a.$thrownJsError
if(s==null)return null
return A.d4(s)},
pD(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.a8(a,s)
a.$thrownJsError=s
s.stack=""}},
P(a){throw A.b(A.hr(a))},
a(a,b){if(a==null)J.aa(a)
throw A.b(A.hs(a,b))},
hs(a,b){var s,r="index"
if(!A.o(b))return new A.b2(!0,b,r,null)
s=A.j(J.aa(a))
if(b<0||b>=s)return A.hJ(b,s,a,r)
return A.lD(b,r)},
rV(a,b,c){if(a<0||a>c)return A.ac(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.ac(b,a,c,"end",null)
return new A.b2(!0,b,"end",null)},
hr(a){return new A.b2(!0,a,null,null)},
kz(a){return a},
b(a){return A.a8(a,new Error())},
a8(a,b){var s
if(a==null)a=new A.bQ()
b.dartException=a
s=A.tp
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
tp(){return J.bn(this.dartException)},
k(a,b){throw A.a8(a,b==null?new Error():b)},
d(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.k(A.qT(a,b,c),s)},
qT(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.eA("'"+s+"': Cannot "+o+" "+l+k+n)},
a9(a){throw A.b(A.aI(a))},
bR(a){var s,r,q,p,o,n
a=A.tg(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.i([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.iw(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
ix(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
ng(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
ls(a,b){var s=b==null,r=s?null:b.method
return new A.fz(a,r,s?null:b.receiver)},
aB(a){var s
if(a==null)return new A.i1(a)
if(a instanceof A.dX){s=a.a
return A.cu(a,s==null?A.c1(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.cu(a,a.dartException)
return A.rH(a)},
cu(a,b){if(t.fz.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
rH(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.b.K(r,16)&8191)===10)switch(q){case 438:return A.cu(a,A.ls(A.K(s)+" (Error "+q+")",null))
case 445:case 5007:A.K(s)
return A.cu(a,new A.el())}}if(a instanceof TypeError){p=$.ot()
o=$.ou()
n=$.ov()
m=$.ow()
l=$.oz()
k=$.oA()
j=$.oy()
$.ox()
i=$.oC()
h=$.oB()
g=p.aW(s)
if(g!=null)return A.cu(a,A.ls(A.E(s),g))
else{g=o.aW(s)
if(g!=null){g.method="call"
return A.cu(a,A.ls(A.E(s),g))}else if(n.aW(s)!=null||m.aW(s)!=null||l.aW(s)!=null||k.aW(s)!=null||j.aW(s)!=null||m.aW(s)!=null||i.aW(s)!=null||h.aW(s)!=null){A.E(s)
return A.cu(a,new A.el())}}return A.cu(a,new A.fU(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.ev()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.cu(a,new A.b2(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.ev()
return a},
d4(a){var s
if(a instanceof A.dX)return a.b
if(a==null)return new A.f5(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.f5(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
ct(a){if(a==null)return J.a4(a)
if(typeof a=="object")return A.en(a)
return J.a4(a)},
rZ(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.j(0,a[s],a[r])}return b},
t_(a,b){var s,r=a.length
for(s=0;s<r;++s)b.k(0,a[s])
return b},
r9(a,b,c,d,e,f){t.Y.a(a)
switch(A.j(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.b(new A.j4("Unsupported number of arguments for wrapped closure"))},
dK(a,b){var s=a.$identity
if(!!s)return s
s=A.rS(a,b)
a.$identity=s
return s},
rS(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.r9)},
p5(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.fP().constructor.prototype):Object.create(new A.d8(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.mD(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.p1(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.mD(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
p1(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.b("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.p_)}throw A.b("Error in functionType of tearoff")},
p2(a,b,c,d){var s=A.mC
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
mD(a,b,c,d){if(c)return A.p4(a,b,d)
return A.p2(b.length,d,a,b)},
p3(a,b,c,d){var s=A.mC,r=A.p0
switch(b?-1:a){case 0:throw A.b(new A.fN("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
p4(a,b,c){var s,r
if($.mA==null)$.mA=A.mz("interceptor")
if($.mB==null)$.mB=A.mz("receiver")
s=b.length
r=A.p3(s,c,a,b)
return r},
m8(a){return A.p5(a)},
p_(a,b){return A.fe(v.typeUniverse,A.aO(a.a),b)},
mC(a){return a.a},
p0(a){return a.b},
mz(a){var s,r,q,p=new A.d8("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.b(A.a0("Field name "+a+" not found.",null))},
kD(a){return v.getIsolateTag(a)},
z(){throw A.b(new A.hk(null))},
um(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
t8(a){var s,r,q,p,o,n=A.E($.oe.$1(a)),m=$.kB[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.kK[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.hm($.o5.$2(a,n))
if(q!=null){m=$.kB[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.kK[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.kO(s)
$.kB[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.kK[n]=s
return s}if(p==="-"){o=A.kO(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.oh(a,s)
if(p==="*")throw A.b(A.nh(n))
if(v.leafTags[n]===true){o=A.kO(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.oh(a,s)},
oh(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.mc(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
kO(a){return J.mc(a,!1,null,!!a.$iaQ)},
ta(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.kO(s)
else return J.mc(s,c,null,null)},
t3(){if(!0===$.ma)return
$.ma=!0
A.t4()},
t4(){var s,r,q,p,o,n,m,l
$.kB=Object.create(null)
$.kK=Object.create(null)
A.t2()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.oj.$1(o)
if(n!=null){m=A.ta(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
t2(){var s,r,q,p,o,n,m=B.ag()
m=A.dJ(B.ah,A.dJ(B.ai,A.dJ(B.Y,A.dJ(B.Y,A.dJ(B.aj,A.dJ(B.ak,A.dJ(B.al(B.X),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.oe=new A.kG(p)
$.o5=new A.kH(o)
$.oj=new A.kI(n)},
dJ(a,b){return a(b)||b},
qr(a,b){var s,r
for(s=0;s<a.length;++s){r=a[s]
if(!(s<b.length))return A.a(b,s)
if(!J.n(r,b[s]))return!1}return!0},
rT(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
mM(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.b(A.r("Illegal RegExp pattern ("+String(o)+")",a,null))},
tg(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
eS:function eS(a){this.a=a},
eT:function eT(a){this.a=a},
eU:function eU(a){this.a=a},
eV:function eV(a){this.a=a},
C:function C(a,b){this.a=a
this.b=b},
cl:function cl(a){this.a=a},
du:function du(a,b){this.a=a
this.b=b},
eW:function eW(a,b){this.a=a
this.b=b},
aL:function aL(a,b,c){this.a=a
this.b=b
this.c=c},
eX:function eX(a,b,c){this.a=a
this.b=b
this.c=c},
dv:function dv(a,b,c){this.a=a
this.b=b
this.c=c},
eY:function eY(a,b,c){this.a=a
this.b=b
this.c=c},
cm:function cm(a,b,c){this.a=a
this.b=b
this.c=c},
dw:function dw(a,b,c){this.a=a
this.b=b
this.c=c},
cn:function cn(a){this.a=a},
dx:function dx(a){this.a=a},
eZ:function eZ(a){this.a=a},
f_:function f_(a){this.a=a},
dy:function dy(a){this.a=a},
dz:function dz(a){this.a=a},
dA:function dA(a){this.a=a},
f0:function f0(a){this.a=a},
bX:function bX(a){this.a=a},
f1:function f1(a){this.a=a},
f2:function f2(a){this.a=a},
co:function co(a){this.a=a},
cp:function cp(a){this.a=a},
dR:function dR(){},
cB:function cB(a,b,c){this.a=a
this.b=b
this.$ti=c},
eM:function eM(a,b){this.a=a
this.$ti=b},
cU:function cU(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dS:function dS(){},
T:function T(a,b,c){this.a=a
this.b=b
this.$ti=c},
i4:function i4(a){this.a=a},
et:function et(){},
iw:function iw(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
el:function el(){},
fz:function fz(a,b,c){this.a=a
this.b=b
this.c=c},
fU:function fU(a){this.a=a},
i1:function i1(a){this.a=a},
dX:function dX(a,b){this.a=a
this.b=b},
f5:function f5(a){this.a=a
this.b=null},
c4:function c4(){},
fm:function fm(){},
fn:function fn(){},
fS:function fS(){},
fP:function fP(){},
d8:function d8(a,b){this.a=a
this.b=b},
fN:function fN(a){this.a=a},
hk:function hk(a){this.a=a},
b4:function b4(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
hL:function hL(a){this.a=a},
hP:function hP(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
ag:function ag(a,b){this.a=a
this.$ti=b},
e7:function e7(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
cF:function cF(a,b){this.a=a
this.$ti=b},
ab:function ab(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
aR:function aR(a,b){this.a=a
this.$ti=b},
e6:function e6(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
Z:function Z(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
kG:function kG(a){this.a=a},
kH:function kH(a){this.a=a},
kI:function kI(a){this.a=a},
N:function N(){},
ck:function ck(){},
dt:function dt(){},
be:function be(){},
ad:function ad(){},
fy:function fy(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
eN:function eN(a){this.b=a},
fW:function fW(a,b,c){this.a=a
this.b=b
this.c=c},
dn:function dn(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
tn(a){throw A.a8(A.mN(a),new Error())},
J(){throw A.a8(A.pk(""),new Error())},
to(){throw A.a8(A.pj(""),new Error())},
b0(){throw A.a8(A.mN(""),new Error())},
bu(){var s=new A.iJ()
return s.b=s},
iJ:function iJ(){this.b=null},
bw(a,b,c){},
by(a){return a},
ps(a,b,c){A.bw(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
lx(a){return new Float32Array(a)},
eb(a){return new Float32Array(A.by(a))},
hX(a,b,c){A.bw(a,b,c)
if(c==null)c=B.b.P(a.byteLength-b,4)
return new Float32Array(a,b,c)},
ly(a){return new Float64Array(a)},
pv(a,b,c){A.bw(a,b,c)
c=B.b.P(a.byteLength-b,8)
return new Float64Array(a,b,c)},
hY(a){return new Int32Array(a)},
ee(a,b,c){A.bw(a,b,c)
if(c==null)c=B.b.P(a.byteLength-b,4)
return new Int32Array(a,b,c)},
ej(a){return new Uint32Array(a)},
lz(a,b,c){A.bw(a,b,c)
if(c==null)c=B.b.P(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
i_(a){return new Uint8Array(a)},
lA(a,b,c){A.bw(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
c2(a,b,c){if(a>>>0!==a||a>=c)throw A.b(A.hs(b,a))},
hn(a,b,c){var s
if(!(a>>>0!==a))if(b==null)s=a>c
else s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.b(A.rV(a,b,c))
if(b==null)return c
return b},
c8:function c8(){},
dh:function dh(){},
eg:function eg(){},
k1:function k1(a){this.a=a},
e9:function e9(){},
av:function av(){},
c9:function c9(){},
aS:function aS(){},
dj:function dj(){},
ec:function ec(){},
fF:function fF(){},
ed:function ed(){},
ef:function ef(){},
eh:function eh(){},
ei:function ei(){},
ek:function ek(){},
bK:function bK(){},
eO:function eO(){},
eP:function eP(){},
eQ:function eQ(){},
eR:function eR(){},
lF(a,b){var s=b.c
return s==null?b.c=A.fc(a,"aD",[b.x]):s},
n1(a){var s=a.w
if(s===6||s===7)return A.n1(a.x)
return s===11||s===12},
pN(a){return a.as},
aC(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
aM(a){return A.k0(v.typeUniverse,a,!1)},
d2(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.d2(a1,s,a3,a4)
if(r===s)return a2
return A.ny(a1,r,!0)
case 7:s=a2.x
r=A.d2(a1,s,a3,a4)
if(r===s)return a2
return A.nx(a1,r,!0)
case 8:q=a2.y
p=A.dH(a1,q,a3,a4)
if(p===q)return a2
return A.fc(a1,a2.x,p)
case 9:o=a2.x
n=A.d2(a1,o,a3,a4)
m=a2.y
l=A.dH(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.lR(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.dH(a1,j,a3,a4)
if(i===j)return a2
return A.nz(a1,k,i)
case 11:h=a2.x
g=A.d2(a1,h,a3,a4)
f=a2.y
e=A.rD(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.nw(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.dH(a1,d,a3,a4)
o=a2.x
n=A.d2(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.lS(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.b(A.fk("Attempted to substitute unexpected RTI kind "+a0))}},
dH(a,b,c,d){var s,r,q,p,o=b.length,n=A.k5(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.d2(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
rE(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.k5(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.d2(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
rD(a,b,c,d){var s,r=b.a,q=A.dH(a,r,c,d),p=b.b,o=A.dH(a,p,c,d),n=b.c,m=A.rE(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.h6()
s.a=q
s.b=o
s.c=m
return s},
i(a,b){a[v.arrayRti]=b
return a},
o8(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.t1(s)
return a.$S()}return null},
t6(a,b){var s
if(A.n1(b))if(a instanceof A.c4){s=A.o8(a)
if(s!=null)return s}return A.aO(a)},
aO(a){if(a instanceof A.f)return A.m(a)
if(Array.isArray(a))return A.a7(a)
return A.lU(J.aN(a))},
a7(a){var s=a[v.arrayRti],r=t.B
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
m(a){var s=a.$ti
return s!=null?s:A.lU(a)},
lU(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.r6(a,s)},
r6(a,b){var s=a instanceof A.c4?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.qC(v.typeUniverse,s.name)
b.$ccache=r
return r},
t1(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.k0(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
kF(a){return A.d3(A.m(a))},
m4(a){var s
if(a instanceof A.N)return A.rX(a.$r,a.bO())
s=a instanceof A.c4?A.o8(a):null
if(s!=null)return s
if(t.aJ.b(a))return J.oV(a).a
if(Array.isArray(a))return A.a7(a)
return A.aO(a)},
d3(a){var s=a.r
return s==null?a.r=new A.k_(a):s},
rX(a,b){var s,r,q=b,p=q.length
if(p===0)return t.aK
if(0>=p)return A.a(q,0)
s=A.fe(v.typeUniverse,A.m4(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return A.a(q,r)
s=A.nB(v.typeUniverse,s,A.m4(q[r]))}return A.fe(v.typeUniverse,s,a)},
bl(a){return A.d3(A.k0(v.typeUniverse,a,!1))},
r5(a){var s=this
s.b=A.rB(s)
return s.b(a)},
rB(a){var s,r,q,p,o
if(a===t.K)return A.rf
if(A.d5(a))return A.rj
s=a.w
if(s===6)return A.r2
if(s===1)return A.nT
if(s===7)return A.ra
r=A.rA(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.d5)){a.f="$i"+q
if(q==="w")return A.rd
if(a===t.m)return A.rc
return A.ri}}else if(s===10){p=A.rT(a.x,a.y)
o=p==null?A.nT:p
return o==null?A.c1(o):o}return A.r0},
rA(a){if(a.w===8){if(a===t.S)return A.o
if(a===t.i||a===t.q)return A.re
if(a===t.N)return A.rh
if(a===t.y)return A.bg}return null},
r4(a){var s=this,r=A.r_
if(A.d5(s))r=A.qL
else if(s===t.K)r=A.c1
else if(A.dM(s)){r=A.r1
if(s===t.aV)r=A.qJ
else if(s===t.bl)r=A.hm
else if(s===t.fU)r=A.qH
else if(s===t.jh)r=A.nI
else if(s===t.jX)r=A.qI
else if(s===t.mU)r=A.qK}else if(s===t.S)r=A.j
else if(s===t.N)r=A.E
else if(s===t.y)r=A.az
else if(s===t.q)r=A.dD
else if(s===t.i)r=A.R
else if(s===t.m)r=A.G
s.a=r
return s.a(a)},
r0(a){var s=this
if(a==null)return A.dM(s)
return A.of(v.typeUniverse,A.t6(a,s),s)},
r2(a){if(a==null)return!0
return this.x.b(a)},
ri(a){var s,r=this
if(a==null)return A.dM(r)
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.aN(a)[s]},
rd(a){var s,r=this
if(a==null)return A.dM(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.aN(a)[s]},
rc(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.f)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
nS(a){if(typeof a=="object"){if(a instanceof A.f)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
r_(a){var s=this
if(a==null){if(A.dM(s))return a}else if(s.b(a))return a
throw A.a8(A.nL(a,s),new Error())},
r1(a){var s=this
if(a==null||s.b(a))return a
throw A.a8(A.nL(a,s),new Error())},
nL(a,b){return new A.dC("TypeError: "+A.nk(a,A.aG(b,null)))},
o7(a,b,c,d){if(A.of(v.typeUniverse,a,b))return a
throw A.a8(A.qu("The type argument '"+A.aG(a,null)+"' is not a subtype of the type variable bound '"+A.aG(b,null)+"' of type variable '"+c+"' in '"+d+"'."),new Error())},
nk(a,b){return A.hF(a)+": type '"+A.aG(A.m4(a),null)+"' is not a subtype of type '"+b+"'"},
qu(a){return new A.dC("TypeError: "+a)},
b_(a,b){return new A.dC("TypeError: "+A.nk(a,b))},
ra(a){var s=this
return s.x.b(a)||A.lF(v.typeUniverse,s).b(a)},
rf(a){return a!=null},
c1(a){if(a!=null)return a
throw A.a8(A.b_(a,"Object"),new Error())},
rj(a){return!0},
qL(a){return a},
nT(a){return!1},
bg(a){return!0===a||!1===a},
az(a){if(!0===a)return!0
if(!1===a)return!1
throw A.a8(A.b_(a,"bool"),new Error())},
qH(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.a8(A.b_(a,"bool?"),new Error())},
R(a){if(typeof a=="number")return a
throw A.a8(A.b_(a,"double"),new Error())},
qI(a){if(typeof a=="number")return a
if(a==null)return a
throw A.a8(A.b_(a,"double?"),new Error())},
o(a){return typeof a=="number"&&Math.floor(a)===a},
j(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.a8(A.b_(a,"int"),new Error())},
qJ(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.a8(A.b_(a,"int?"),new Error())},
re(a){return typeof a=="number"},
dD(a){if(typeof a=="number")return a
throw A.a8(A.b_(a,"num"),new Error())},
nI(a){if(typeof a=="number")return a
if(a==null)return a
throw A.a8(A.b_(a,"num?"),new Error())},
rh(a){return typeof a=="string"},
E(a){if(typeof a=="string")return a
throw A.a8(A.b_(a,"String"),new Error())},
hm(a){if(typeof a=="string")return a
if(a==null)return a
throw A.a8(A.b_(a,"String?"),new Error())},
G(a){if(A.nS(a))return a
throw A.a8(A.b_(a,"JSObject"),new Error())},
qK(a){if(a==null)return a
if(A.nS(a))return a
throw A.a8(A.b_(a,"JSObject?"),new Error())},
o2(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aG(a[q],b)
return s},
rv(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.o2(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aG(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
nP(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.i([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.a.k(a4,"T"+(r+q))
for(p=t.iD,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.aG(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.aG(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.aG(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.aG(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.aG(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
aG(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.aG(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.aG(a.x,b)+">"
if(l===8){p=A.rG(a.x)
o=a.y
return o.length>0?p+("<"+A.o2(o,b)+">"):p}if(l===10)return A.rv(a,b)
if(l===11)return A.nP(a,b,null)
if(l===12)return A.nP(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
rG(a){var s=A.ok(a)
if(s!=null)return s
return"minified:"+a},
qD(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
qC(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.k0(a,b,!1)
else if(typeof m=="number"){s=m
r=A.fd(a,5,"#")
q=A.k5(s)
for(p=0;p<s;++p)q[p]=r
o=A.fc(a,b,q)
n[b]=o
return o}else return m},
qB(a,b){return A.nD(a.tR,b)},
qA(a,b){return A.nD(a.eT,b)},
k0(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.nA(a,null,b,!1)
r.set(b,s)
return s},
fe(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.nA(a,b,c,!0)
q.set(c,r)
return r},
nB(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.lR(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
nA(a,b,c,d){return A.qo(A.qi(a,b,c,d))},
cq(a,b){b.a=A.r4
b.b=A.r5
return b},
fd(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.b8(null,null)
s.w=b
s.as=c
r=A.cq(a,s)
a.eC.set(c,r)
return r},
ny(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.qy(a,b,r,c)
a.eC.set(r,s)
return s},
qy(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.d5(b))if(!(b===t.b||b===t.T))if(s!==6)r=s===7&&A.dM(b.x)
if(r)return b
else if(s===1)return t.b}q=new A.b8(null,null)
q.w=6
q.x=b
q.as=c
return A.cq(a,q)},
nx(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.qw(a,b,r,c)
a.eC.set(r,s)
return s},
qw(a,b,c,d){var s,r
if(d){s=b.w
if(A.d5(b)||b===t.K)return b
else if(s===1)return A.fc(a,"aD",[b])
else if(b===t.b||b===t.T)return t.gK}r=new A.b8(null,null)
r.w=7
r.x=b
r.as=c
return A.cq(a,r)},
qz(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.b8(null,null)
s.w=13
s.x=b
s.as=q
r=A.cq(a,s)
a.eC.set(q,r)
return r},
fb(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
qv(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
fc(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.fb(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.b8(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.cq(a,r)
a.eC.set(p,q)
return q},
lR(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.fb(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.b8(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.cq(a,o)
a.eC.set(q,n)
return n},
nz(a,b,c){var s,r,q="+"+(b+"("+A.fb(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.b8(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.cq(a,s)
a.eC.set(q,r)
return r},
nw(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.fb(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.fb(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.qv(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.b8(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.cq(a,p)
a.eC.set(r,o)
return o},
lS(a,b,c,d){var s,r=b.as+("<"+A.fb(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.qx(a,b,c,r,d)
a.eC.set(r,s)
return s},
qx(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.k5(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.d2(a,b,r,0)
m=A.dH(a,c,r,0)
return A.lS(a,n,m,c!==m)}}l=new A.b8(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.cq(a,l)},
qi(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
qo(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.qk(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.np(a,r,l,k,!1)
else if(q===46)r=A.np(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.cV(a.u,a.e,k.pop()))
break
case 94:k.push(A.qz(a.u,k.pop()))
break
case 35:k.push(A.fd(a.u,5,"#"))
break
case 64:k.push(A.fd(a.u,2,"@"))
break
case 126:k.push(A.fd(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.qm(a,k)
break
case 38:A.ql(a,k)
break
case 63:p=a.u
k.push(A.ny(p,A.cV(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.nx(p,A.cV(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.qj(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.nq(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.qp(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.cV(a.u,a.e,m)},
qk(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
np(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.qD(s,o.x)[p]
if(n==null)A.k('No "'+p+'" in "'+A.pN(o)+'"')
d.push(A.fe(s,o,n))}else d.push(p)
return m},
qm(a,b){var s,r=a.u,q=A.no(a,b),p=b.pop()
if(typeof p=="string")b.push(A.fc(r,p,q))
else{s=A.cV(r,a.e,p)
switch(s.w){case 11:b.push(A.lS(r,s,q,a.n))
break
default:b.push(A.lR(r,s,q))
break}}},
qj(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.no(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.cV(p,a.e,o)
q=new A.h6()
q.a=s
q.b=n
q.c=m
b.push(A.nw(p,r,q))
return
case-4:b.push(A.nz(p,b.pop(),s))
return
default:throw A.b(A.fk("Unexpected state under `()`: "+A.K(o)))}},
ql(a,b){var s=b.pop()
if(0===s){b.push(A.fd(a.u,1,"0&"))
return}if(1===s){b.push(A.fd(a.u,4,"1&"))
return}throw A.b(A.fk("Unexpected extended operation "+A.K(s)))},
no(a,b){var s=b.splice(a.p)
A.nq(a.u,a.e,s)
a.p=b.pop()
return s},
cV(a,b,c){if(typeof c=="string")return A.fc(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.qn(a,b,c)}else return c},
nq(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.cV(a,b,c[s])},
qp(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.cV(a,b,c[s])},
qn(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.b(A.fk("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.b(A.fk("Bad index "+c+" for "+b.C(0)))},
of(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.am(a,b,null,c,null)
r.set(c,s)}return s},
am(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.d5(d))return!0
s=b.w
if(s===4)return!0
if(A.d5(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.am(a,c[b.x],c,d,e))return!0
q=d.w
p=t.b
if(b===p||b===t.T){if(q===7)return A.am(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.am(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.am(a,b.x,c,d,e))return!1
return A.am(a,A.lF(a,b),c,d,e)}if(s===6)return A.am(a,p,c,d,e)&&A.am(a,b.x,c,d,e)
if(q===7){if(A.am(a,b,c,d.x,e))return!0
return A.am(a,b,c,A.lF(a,d),e)}if(q===6)return A.am(a,b,c,p,e)||A.am(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Y)return!0
o=s===10
if(o&&d===t.lZ)return!0
if(q===12){if(b===t.dY)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.am(a,j,c,i,e)||!A.am(a,i,e,j,c))return!1}return A.nR(a,b.x,c,d.x,e)}if(q===11){if(b===t.dY)return!0
if(p)return!1
return A.nR(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.rb(a,b,c,d,e)}if(o&&q===10)return A.rg(a,b,c,d,e)
return!1},
nR(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.am(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.am(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.am(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.am(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.am(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
rb(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.fe(a,b,r[o])
return A.nH(a,p,null,c,d.y,e)}return A.nH(a,b.y,null,c,d.y,e)},
nH(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.am(a,b[s],d,e[s],f))return!1
return!0},
rg(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.am(a,r[s],c,q[s],e))return!1
return!0},
dM(a){var s=a.w,r=!0
if(!(a===t.b||a===t.T))if(!A.d5(a))if(s!==6)r=s===7&&A.dM(a.x)
return r},
d5(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.iD},
nD(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
k5(a){return a>0?new Array(a):v.typeUniverse.sEA},
b8:function b8(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
h6:function h6(){this.c=this.b=this.a=null},
k_:function k_(a){this.a=a},
h4:function h4(){},
dC:function dC(a){this.a=a},
q6(){var s,r,q
if(self.scheduleImmediate!=null)return A.rI()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.dK(new A.iD(s),1)).observe(r,{childList:true})
return new A.iC(s,r,q)}else if(self.setImmediate!=null)return A.rJ()
return A.rK()},
q7(a){self.scheduleImmediate(A.dK(new A.iE(t.O.a(a)),0))},
q8(a){self.setImmediate(A.dK(new A.iF(t.O.a(a)),0))},
q9(a){t.O.a(a)
A.qt(0,a)},
qt(a,b){var s=new A.jX()
s.ib(a,b)
return s},
ki(a){return new A.fX(new A.Y($.a_,a.i("Y<0>")),a.i("fX<0>"))},
k8(a,b){a.$2(0,null)
b.b=!0
return b.a},
cZ(a,b){A.qM(a,b)},
k7(a,b){var s,r=b.$ti
r.i("1/").a(a)
s=b.a
if(r.i("aD<1>").b(a))s.eF(a)
else s.eS(a)},
k6(a,b){var s=A.aB(a),r=A.d4(a),q=A.nQ(s,r)
s=new A.aX(s,r)
r=b.b
q=b.a
if(r)q.ca(s)
else q.d4(s)},
qM(a,b){var s,r,q=new A.k9(b),p=new A.ka(b)
if(a instanceof A.Y)a.fZ(q,p,t.z)
else{s=t.z
if(a instanceof A.Y)a.ei(q,p,s)
else{r=new A.Y($.a_,t._)
r.a=8
r.c=a
r.fZ(q,p,s)}}},
kx(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.a_
return r.du(r,t.lD.a(new A.ky(s)),t.H,t.S,t.z)},
nt(a,b,c){return 0},
lm(a,b){var s
b.a(a)
s=new A.Y($.a_,b.i("Y<0>"))
s.d3(a)
return s},
nQ(a,b){var s=$.a_
if(s===B.n)return null
s.iJ(s,a,b)
return null},
r7(a,b){if($.a_!==B.n)A.nQ(a,b)
if(t.fz.b(a)){b=a.gc7()
if(b==null){A.pD(a,B.G)
b=B.G}}else b=B.G
return new A.aX(a,b)},
lM(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.pQ()
b.d4(new A.aX(new A.b2(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.fD(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.bR()
b.c9(n.a)
A.cT(b,p)
return}b.a^=2
o=b.b
o.bS(o,new A.jq(n,b))},
cT(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.v,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.ck(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.cT(e.a,d)
q.a=l
k=l.a}j=e.a.c
q.b=n
q.c=j
if(o){p=d.c
p=(p&1)!==0||(p&15)===8}else p=!0
if(p){i=d.b.b
h=$.a_
if(h!==i)$.a_=i
else h=null
d=d.c
if((d&15)===8)new A.ju(q,e,n).$0()
else if(o){if((d&1)!==0)new A.jt(q,j).$0()}else if((d&2)!==0)new A.js(e,q).$0()
if(h!=null)$.a_=h
d=q.c
if(d instanceof A.Y){p=q.a.$ti
p=p.i("aD<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.cq(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.lM(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.cq(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
rw(a,b){var s=t.U
if(s.b(a))return b.du(b,s.a(a),t.z,t.K,t.l)
s=t.w
if(s.b(a))return b.cp(b,s.a(a),t.z,t.K)
throw A.b(A.fj(a,"onError",u.c))},
rn(){var s,r
for(s=$.dE;s!=null;s=$.dE){$.fh=null
r=s.b
$.dE=r
if(r==null)$.fg=null
s.a.$0()}},
rC(){$.lV=!0
try{A.rn()}finally{$.fh=null
$.lV=!1
if($.dE!=null)$.mn().$1(A.o6())}},
o3(a){var s=new A.fY(a),r=$.fg
if(r==null){$.dE=$.fg=s
if(!$.lV)$.mn().$1(A.o6())}else $.fg=r.b=s},
rz(a){var s,r,q,p=$.dE
if(p==null){A.o3(a)
$.fh=$.fg
return}s=new A.fY(a)
r=$.fh
if(r==null){s.b=p
$.dE=$.fh=s}else{q=r.b
s.b=q
$.fh=r.b=s
if(q==null)$.fg=s}},
tj(a){var s=$.a_
if(B.n===s){A.m0(B.n,a)
return}A.m0(s,s.co(s,a,t.H))
return},
tJ(a,b){A.m7(a,"stream",t.K)
return new A.hf(b.i("hf<0>"))},
m1(a){return},
qa(a,b){if(b==null)b=A.rM()
if(t.b9.b(b))return a.du(a,t.U.a(b),t.z,t.K,t.l)
if(t.i6.b(b))return a.cp(a,t.w.a(b),t.z,t.K)
throw A.b(A.a0("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
rq(a,b){var s=$.a_
s.ck(s,a,b)},
rp(){},
rx(a,b){A.rz(new A.ko(a,b))},
m0(a,b){if(B.n!==a)b=a.k5(b,t.H)
A.o3(b)},
iD:function iD(a){this.a=a},
iC:function iC(a,b,c){this.a=a
this.b=b
this.c=c},
iE:function iE(a){this.a=a},
iF:function iF(a){this.a=a},
jX:function jX(){},
jY:function jY(a,b){this.a=a
this.b=b},
fX:function fX(a,b){this.a=a
this.b=!1
this.$ti=b},
k9:function k9(a){this.a=a},
ka:function ka(a){this.a=a},
ky:function ky(a){this.a=a},
f9:function f9(a,b){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.$ti=b},
dB:function dB(a,b){this.a=a
this.$ti=b},
aX:function aX(a,b){this.a=a
this.b=b},
h0:function h0(){},
eG:function eG(a,b){this.a=a
this.$ti=b},
bV:function bV(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
Y:function Y(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
jn:function jn(a,b){this.a=a
this.b=b},
jr:function jr(a,b){this.a=a
this.b=b},
jq:function jq(a,b){this.a=a
this.b=b},
jp:function jp(a,b){this.a=a
this.b=b},
jo:function jo(a,b){this.a=a
this.b=b},
ju:function ju(a,b,c){this.a=a
this.b=b
this.c=c},
jv:function jv(a,b){this.a=a
this.b=b},
jw:function jw(a){this.a=a},
jt:function jt(a,b){this.a=a
this.b=b},
js:function js(a,b){this.a=a
this.b=b},
fY:function fY(a){this.a=a
this.b=null},
ew:function ew(){},
im:function im(a,b){this.a=a
this.b=b},
io:function io(a,b){this.a=a
this.b=b},
f6:function f6(){},
jV:function jV(a){this.a=a},
jU:function jU(a){this.a=a},
fZ:function fZ(){},
dp:function dp(a,b,c,d,e){var _=this
_.a=null
_.b=0
_.c=null
_.d=a
_.e=b
_.f=c
_.r=d
_.$ti=e},
dq:function dq(a,b){this.a=a
this.$ti=b},
dr:function dr(a,b,c,d,e,f){var _=this
_.w=a
_.a=b
_.c=c
_.d=d
_.e=e
_.r=_.f=null
_.$ti=f},
eH:function eH(){},
iH:function iH(a){this.a=a},
f8:function f8(){},
ci:function ci(){},
cO:function cO(a,b){this.b=a
this.a=null
this.$ti=b},
h1:function h1(){},
bc:function bc(a){var _=this
_.a=0
_.c=_.b=null
_.$ti=a},
jK:function jK(a,b){this.a=a
this.b=b},
hf:function hf(a){this.$ti=a},
iA:function iA(){},
iB:function iB(a,b,c){this.a=a
this.b=b
this.c=c},
ko:function ko(a,b){this.a=a
this.b=b},
pl(a,b){return new A.b4(a.i("@<0>").U(b).i("b4<1,2>"))},
pm(a,b,c){return b.i("@<0>").U(c).i("lu<1,2>").a(A.rZ(a,new A.b4(b.i("@<0>").U(c).i("b4<1,2>"))))},
B(a,b){return new A.b4(a.i("@<0>").U(b).i("b4<1,2>"))},
pn(a){return new A.bb(a.i("bb<0>"))},
mO(a){return new A.bb(a.i("bb<0>"))},
po(a,b){return b.i("lv<0>").a(A.t_(a,new A.bb(b.i("bb<0>"))))},
lP(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
fC(a,b,c){var s=A.pl(b,c)
s.av(0,a)
return s},
pp(a,b){var s=t.bP
return J.mv(s.a(a),s.a(b))},
lw(a){var s,r
if(A.mb(a))return"{...}"
s=new A.bP("")
try{r={}
B.a.k($.aW,a)
s.a+="{"
r.a=!0
a.aV(0,new A.hT(r,s))
s.a+="}"}finally{if(0>=$.aW.length)return A.a($.aW,-1)
$.aW.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
bb:function bb(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
aU:function aU(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
ha:function ha(a){this.a=a
this.c=this.b=null},
bW:function bW(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
D:function D(){},
H:function H(){},
hR:function hR(a){this.a=a},
hS:function hS(a){this.a=a},
hT:function hT(a,b){this.a=a
this.b=b},
bM:function bM(){},
f3:function f3(){},
rr(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.aB(r)
q=A.r(String(s),null,null)
throw A.b(q)}q=A.kb(p)
return q},
kb(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.h8(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.kb(a[s])
return a},
qF(a,b,c){var s,r,q,p,o,n=c-b
if(n<=4096)s=$.oJ()
else s=new Uint8Array(n)
for(r=a.length,q=0;q<n;++q){p=b+q
if(!(p<r))return A.a(a,p)
o=a[p]
if((o&255)!==o)o=255
s[q]=o}return s},
qE(a,b,c,d){var s=a?$.oI():$.oH()
if(s==null)return null
if(0===c&&d===b.length)return A.nC(s,b)
return A.nC(s,b.subarray(c,d))},
nC(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
qG(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
h8:function h8(a,b){this.a=a
this.b=b
this.c=null},
jB:function jB(a){this.a=a},
h9:function h9(a){this.a=a},
k3:function k3(){},
k2:function k2(){},
fo:function fo(){},
fr:function fr(){},
fA:function fA(){},
hM:function hM(a){this.a=a},
iz:function iz(){},
k4:function k4(a){this.b=0
this.c=a},
hl:function hl(a){this.a=a
this.b=16
this.c=0},
pa(a){var s=!0
if(typeof a!="number")s=typeof a=="string"
if(s)A.mE(a)},
mE(a){throw A.b(A.fj(a,"object","Expandos are not allowed on strings, numbers, bools, records or null"))},
o9(a){var s=A.i5(a)
if(s!=null)return s
throw A.b(A.r("Invalid double",a,null))},
p8(a,b){a=A.a8(a,new Error())
if(a==null)a=A.c1(a)
a.stack=b.C(0)
throw a},
aY(a,b,c,d){var s,r=c?J.lq(a,d):J.lp(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
fD(a,b,c){var s,r=A.i([],c.i("t<0>"))
for(s=J.bm(a);s.u();)B.a.k(r,c.a(s.gB()))
r.$flags=1
return r},
ah(a,b){var s,r
if(Array.isArray(a))return A.i(a.slice(0),b.i("t<0>"))
s=A.i([],b.i("t<0>"))
for(r=J.bm(a);r.u();)B.a.k(s,r.gB())
return s},
cG(a,b){var s=A.fD(a,!1,b)
s.$flags=3
return s},
cL(a,b,c){var s,r
A.aJ(b,"start")
s=c-b
if(s<0)throw A.b(A.ac(c,b,null,"end",null))
if(s===0)return""
r=A.pR(a,b,c)
return r},
pR(a,b,c){var s=a.length
if(b>=s)return""
return A.pC(a,b,c==null||c>s?s:c)},
fK(a){return new A.fy(a,A.mM(a,!1,!0,!1,!1,""))},
n4(a,b,c){var s=J.bm(b)
if(!s.u())return a
if(c.length===0){do a+=A.K(s.gB())
while(s.u())}else{a+=A.K(s.gB())
while(s.u())a=a+c+A.K(s.gB())}return a},
pQ(){return A.d4(new Error())},
lk(a,b,c){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw A.b(A.fj(b,"name","No enum value with that name"))},
hF(a){if(typeof a=="number"||A.bg(a)||a==null)return J.bn(a)
if(typeof a=="string")return JSON.stringify(a)
return A.mW(a)},
p9(a,b){A.m7(a,"error",t.K)
A.m7(b,"stackTrace",t.l)
A.p8(a,b)},
fk(a){return new A.dP(a)},
a0(a,b){return new A.b2(!1,null,b,a)},
fj(a,b,c){return new A.b2(!0,a,b,c)},
hz(a,b,c){return a},
lD(a,b){return new A.eq(null,null,!0,a,b,"Value not in range")},
ac(a,b,c,d,e){return new A.eq(b,c,!0,a,d,"Invalid value")},
b7(a,b,c){if(0>a||a>c)throw A.b(A.ac(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.b(A.ac(b,a,c,"end",null))
return b}return c},
aJ(a,b){if(a<0)throw A.b(A.ac(a,0,null,b,null))
return a},
hJ(a,b,c,d){return new A.fu(b,!0,a,d,"Index out of range")},
bT(a){return new A.eA(a)},
nh(a){return new A.fT(a)},
as(a){return new A.bO(a)},
aI(a){return new A.fp(a)},
r(a,b,c){return new A.bo(a,b,c)},
pd(a,b,c){var s,r
if(A.mb(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.i([],t.s)
B.a.k($.aW,a)
try{A.rk(a,s)}finally{if(0>=$.aW.length)return A.a($.aW,-1)
$.aW.pop()}r=A.n4(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
lo(a,b,c){var s,r
if(A.mb(a))return b+"..."+c
s=new A.bP(b)
B.a.k($.aW,a)
try{r=s
r.a=A.n4(r.a,a,", ")}finally{if(0>=$.aW.length)return A.a($.aW,-1)
$.aW.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
rk(a,b){var s,r,q,p,o,n,m,l=a.gG(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.u())return
s=A.K(l.gB())
B.a.k(b,s)
k+=s.length+2;++j}if(!l.u()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gB();++j
if(!l.u()){if(j<=4){B.a.k(b,A.K(p))
return}r=A.K(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gB();++j
for(;l.u();p=o,o=n){n=l.gB();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.a.k(b,"...")
return}}q=A.K(p)
r=A.K(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.a.k(b,m)
B.a.k(b,q)
B.a.k(b,r)},
mR(a,b,c,d,e){return new A.bC(a,b.i("@<0>").U(c).U(d).U(e).i("bC<1,2,3,4>"))},
cJ(a,b,c,d,e,f){var s
if(B.i===c){s=J.a4(a)
b=J.a4(b)
return A.ex(A.ak(A.ak($.dN(),s),b))}if(B.i===d){s=J.a4(a)
b=J.a4(b)
c=J.a4(c)
return A.ex(A.ak(A.ak(A.ak($.dN(),s),b),c))}if(B.i===e){s=J.a4(a)
b=J.a4(b)
c=J.a4(c)
d=J.a4(d)
return A.ex(A.ak(A.ak(A.ak(A.ak($.dN(),s),b),c),d))}if(B.i===f){s=J.a4(a)
b=J.a4(b)
c=J.a4(c)
d=J.a4(d)
e=J.a4(e)
return A.ex(A.ak(A.ak(A.ak(A.ak(A.ak($.dN(),s),b),c),d),e))}s=J.a4(a)
b=J.a4(b)
c=J.a4(c)
d=J.a4(d)
e=J.a4(e)
f=J.a4(f)
f=A.ex(A.ak(A.ak(A.ak(A.ak(A.ak(A.ak($.dN(),s),b),c),d),e),f))
return f},
em(a){var s,r,q=$.dN()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.a9)(a),++r)q=A.ak(q,J.a4(a[r]))
return A.ex(q)},
h3:function h3(){},
W:function W(){},
dP:function dP(a){this.a=a},
bQ:function bQ(){},
b2:function b2(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
eq:function eq(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
fu:function fu(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
eA:function eA(a){this.a=a},
fT:function fT(a){this.a=a},
bO:function bO(a){this.a=a},
fp:function fp(a){this.a=a},
fG:function fG(){},
ev:function ev(){},
j4:function j4(a){this.a=a},
bo:function bo(a,b,c){this.a=a
this.b=b
this.c=c},
l:function l(){},
ai:function ai(a,b,c){this.a=a
this.b=b
this.$ti=c},
aw:function aw(){},
f:function f(){},
hi:function hi(){},
il:function il(){this.b=this.a=0},
bP:function bP(a){this.a=a},
ft:function ft(a,b,c){this.a=a
this.b=b
this.$ti=c},
i0:function i0(a){this.a=a},
qN(a,b,c){t.Y.a(a)
if(A.j(c)>=1)return a.$1(b)
return a.$0()},
cs(a,b,c,d){return d.a(a[b].apply(a,c))},
ht(a,b){var s=new A.Y($.a_,b.i("Y<0>")),r=new A.eG(s,b.i("eG<0>"))
a.then(A.dK(new A.kQ(r,b),1),A.dK(new A.kR(r),1))
return s},
kQ:function kQ(a,b){this.a=a
this.b=b},
kR:function kR(a){this.a=a},
lj(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.b7(b,c,B.b.a4(a.byteLength,s))
return J.oO(B.o.gb6(a),a.byteOffset+b*s,(c-b)*s)},
iy(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.b7(b,c,B.b.a4(a.byteLength,s))
return J.oR(J.oT(a),a.byteOffset+b*s,(c-b)*s)},
mG(a,b,c){var s=a.BYTES_PER_ELEMENT,r=(A.b7(b,c,B.b.a4(a.byteLength,s))-b)*s
if(B.b.aj(r,4)!==0)throw A.b(A.a0(u.i,null))
return J.oP(B.e.gb6(a),a.byteOffset+b*s,B.b.P(r,4))},
fs:function fs(){},
lQ(a,b){var s=b>0&&b<=1024?A.aY(b,null,!1,t.l7):null
return new A.hd(a,b,s,b<=0||b>1024?A.B(t.S,t.nS):null)},
d7(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
mx(a,b){return(B.b.dA(a,b)|B.b.ew(a,32-b))>>>0},
hB(a,b,c,d){var s=A.mx(A.d7((a^c)>>>0,2246822519),13),r=A.mx(A.d7((b^d)>>>0,3266489917),17)
s=A.d7(s+r>>>0,668265263)
return new A.C(s,A.d7((r^s>>>16)>>>0,374761393))},
my(a,b,c){var s=a^c,r=b+A.d7(c,2654435761)>>>0
s=A.d7((s^s>>>15)>>>0,2246822519)
s=(s^s>>>13)>>>0
r=A.d7((r^r>>>16)>>>0,3266489917)
r=(r^r>>>15)>>>0
return new A.C(s,s===0&&r===0?1:r)},
oY(a,b,c){var s,r,q,p,o,n,m,l
for(s=a.length,r=c.$flags|0,q=0,p=0;p<b;++p){if(!(q<s))return A.a(a,q)
o=a[q]
n=q+1
if(!(n<s))return A.a(a,n)
n=a[n]
m=q+2
if(!(m<s))return A.a(a,m)
m=a[m]
l=q+3
if(!(l<s))return A.a(a,l)
l=a[l]
r&2&&A.d(c)
if(!(p<c.length))return A.a(c,p)
c[p]=(o|n<<8|m<<16|l<<24)>>>0
q+=4}},
oZ(a,b,c){var s,r,q,p,o,n,m
for(s=a.length,r=c.$flags|0,q=0,p=0;p<b;++p){if(!(p<s))return A.a(a,p)
o=a[p]
r&2&&A.d(c)
n=c.length
if(!(q<n))return A.a(c,q)
c[q]=o
m=q+1
if(!(m<n))return A.a(c,m)
c[m]=o>>>8
m=q+2
if(!(m<n))return A.a(c,m)
c[m]=o>>>16
m=q+3
if(!(m<n))return A.a(c,m)
c[m]=o>>>24
q+=4}},
cW:function cW(a,b){this.a=a
this.b=b},
jM:function jM(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=0},
ep:function ep(a){this.a=a},
cX:function cX(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.w=_.r=null},
hd:function hd(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.z=_.y=_.x=_.f=_.e=0},
hA:function hA(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=4194304
_.d=134217728
_.e=b
_.w=!0
_.y=c
_.z=d
_.as=_.Q=null
_.CW=_.ch=_.ay=_.ax=_.at=0
_.cy=!1
_.fr=_.dy=_.dx=_.db=0
_.fx=e
_.fy=f
_.go=g
_.id=h
_.k1=i
_.k2=j
_.k3=k
_.k4=l
_.p1=_.ok=0},
hQ:function hQ(a,b){this.a=a
this.b=b
this.c=0},
aq(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
d1(a,b){return(B.b.dA(a,b)|B.b.ew(a,32-b))>>>0},
fM(a,b,c){var s,r,q,p,o,n
if(c<=0)return
if(c<=8){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=0}return}p=$.oq()
s=b+c
for(o=b;o<s;o=n){n=o+16384
B.k.v(a,o,n<s?n:s,p)}},
fL(a,b,c){var s,r,q,p,o,n
if(c<=0)return
if(c<=16){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=0}return}p=$.op()
s=b+c
for(o=b;o<s;o=n){n=o+65536
B.o.v(a,o,n<s?n:s,p)}},
n_(a,b,c,d){var s,r,q,p,o,n,m
if(c<=12){s=b+c
for(r=a.$flags|0,q=b;q<s;++q){r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=d}return}a.$flags&2&&A.d(a)
r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
a[b]=d
p=b+1
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+2
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+3
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+4
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+5
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+6
if(!(p<r))return A.a(a,p)
a[p]=d
p=b+7
if(!(p<r))return A.a(a,p)
a[p]=d
for(o=8;o<c;){n=c-o
m=o<n?o:n
r=b+o
B.k.R(a,r,r+m,a,b)
o+=m}},
mZ(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=d&255,h=d>>>8&255,g=d>>>16&255,f=d>>>24&255,e=c<<2>>>0
if(c<=8){s=b+e
for(r=a.$flags|0,q=b;q<s;){r&2&&A.d(a)
p=a.length
if(!(q>=0&&q<p))return A.a(a,q)
a[q]=i
o=q+1
if(!(o<p))return A.a(a,o)
a[o]=h
o=q+2
if(!(o<p))return A.a(a,o)
a[o]=g
o=q+3
if(!(o<p))return A.a(a,o)
a[o]=f
q+=4}return}for(r=a.$flags|0,n=0;n<16;n+=4){p=b+n
r&2&&A.d(a)
o=a.length
if(!(p>=0&&p<o))return A.a(a,p)
a[p]=i
m=p+1
if(!(m<o))return A.a(a,m)
a[m]=h
m=p+2
if(!(m<o))return A.a(a,m)
a[m]=g
p+=3
if(!(p<o))return A.a(a,p)
a[p]=f}for(l=16;l<e;){k=e-l
j=l<k?l:k
r=b+l
B.o.R(a,r,r+j,a,b)
l+=j}},
pH(a,b,c){var s,r,q,p,o,n=c-3
for(s=a.length;b<n;){if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
q=a[q]
p=b+2
if(!(p<s))return A.a(a,p)
p=a[p]
o=b+3
if(!(o<s))return A.a(a,o)
if((r|q|p|a[o])>>>0!==0)break
b+=4}for(;;){if(b<c){if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]===0}else r=!1
if(!r)break;++b}return b},
pG(a,b,c,d){var s,r,q,p=c-3
for(s=a.length;b<p;){if(!(b>=0&&b<s))return A.a(a,b)
r=!0
if(a[b]===d){q=b+1
if(!(q<s))return A.a(a,q)
if(a[q]===d){q=b+2
if(!(q<s))return A.a(a,q)
if(a[q]===d){r=b+3
if(!(r<s))return A.a(a,r)
r=a[r]!==d}}}if(r)break
b+=4}for(;;){if(b<c){if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]===d}else r=!1
if(!r)break;++b}return b},
cK(a,b,c,d,e,f,g,h,i){var s,r,q,p,o,n,m=3266489917,l=(h&65535|(i&65535)<<16)>>>0,k=A.aq(A.d1(((2654435761^(d&65535|(e&65535)<<16))>>>0)+A.aq(l,m)>>>0,13),668265263),j=A.aq(A.d1(((2246822519^(f&65535|(g&65535)<<16))>>>0)+A.aq(l,374761393)>>>0,17),2654435761)
if(a!=null&&h>0&&i>0)for(s=a.length,r=0;r<i;++r){q=b+(g+r)*c+f
p=q+h
for(o=q;o<p;++o){if(!(o>=0&&o<s))return A.a(a,o)
n=a[o]
k=A.aq(A.d1(k+A.aq(n,m)>>>0,17),668265263)
j=A.aq(A.d1((j^A.aq(n,374761393))>>>0,13),2246822507)}}return A.mY(k,j)},
mY(a,b){var s=3266489917
a=A.aq((a^a>>>15)>>>0,2246822519)
a=A.aq((a^a>>>13)>>>0,s)
a=(a^a>>>16)>>>0
b=A.aq((b^b>>>16)>>>0,s)
b=A.aq((b^b>>>13)>>>0,668265263)
b=(b^b>>>15)>>>0
return new A.C(a,a===0&&b===0?1:b)},
pK(b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4=3266489917,b5=c4*c5,b6=c7<b5?c7:b5
if(c8){s=(c4&65535|(c5&65535)<<16)>>>0
r=A.aq(A.d1(((2654435761^(c0&65535|(c1&65535)<<16))>>>0)+A.aq(s,b4)>>>0,13),668265263)
q=A.aq(A.d1(((2246822519^(c2&65535|(c3&65535)<<16))>>>0)+A.aq(s,374761393)>>>0,17),2654435761)}else{r=0
q=0}for(p=b7.length,o=c6.length,n=0,m=-1,l=-1,k=0,j=!1,i=0;i<c5;++i){h=b8+(c3+i)*b9+c2
g=h+c4
if(c8)for(f=h;f<g;++f){if(!(f>=0&&f<p))return A.a(b7,f)
e=b7[f]
r=A.aq(A.d1(r+A.aq(e,b4)>>>0,17),668265263)
q=A.aq(A.d1((q^A.aq(e,374761393))>>>0,13),2246822507)}if(!j){d={}
j=!0
c=h>=0&&g<=p
d.a=h
for(;;){b=d.a
if(!(b<g)){j=!1
break}A:{if(!(b>=0&&b<p))return A.a(b7,b)
a=b7[b]
if(a===0){a0=c?A.pH(b7,b+1,g):new A.ig(d,g,b7).$0()
b=d.a
a1=a0-b
if(a1<2)a2=m!==2&&a1>=1
else a2=!0
if(a2){if(m===0){if(!(l>=0&&l<o))return A.a(c6,l)
b=c6[l]
c6.$flags&2&&A.d(c6)
c6[l]=b+a1}else{a3=n+1
if(a3>=b6)break
c6.$flags&2&&A.d(c6)
if(!(n>=0&&n<o))return A.a(c6,n)
c6[n]=a1
l=n
n=a3
m=0}d.a=a0
break A}}else{a2=b+2
a4=!1
if(a2<g){a5=b+1
if(!(a5<p))return A.a(b7,a5)
if(b7[a5]===a){if(!(a2<p))return A.a(b7,a2)
a2=b7[a2]===a}else a2=a4}else a2=a4
if(a2){a0=c?A.pG(b7,b+3,g,a):new A.ih(d,g,b7,a).$0()
a1=a0-d.a
if(m===1&&k===a){if(!(l>=0&&l<o))return A.a(c6,l)
b=c6[l]
c6.$flags&2&&A.d(c6)
c6[l]=b+a1}else{if(n+2>=b6)break
a3=n+1
c6.$flags&2&&A.d(c6)
if(!(n>=0&&n<o))return A.a(c6,n)
c6[n]=(a1|1073741824)>>>0
a6=a3+1
if(!(a3>=0&&a3<o))return A.a(c6,a3)
c6[a3]=a
k=a
l=n
n=a6
m=1}d.a=a0
break A}}a2=d.a=b+1
for(;a2<g;a2=a9){if(!(a2>=0&&a2<p))return A.a(b7,a2)
a7=b7[a2]
if(a7===0){a4=a2+1
if(a4<g){if(!(a4<p))return A.a(b7,a4)
a4=b7[a4]===0}else a4=!1
if(a4)break}else{a4=a2+2
a5=!1
if(a4<g){a8=a2+1
if(!(a8<p))return A.a(b7,a8)
if(b7[a8]===a7){if(!(a4<p))return A.a(b7,a4)
a4=b7[a4]===a7}else a4=a5}else a4=a5
if(a4)break}a9=a2+1
d.a=a9}b0=a2-b
if(m===2){a3=n+b0
if(a3>=b6)break
if(!(l>=0&&l<o))return A.a(c6,l)
a2=c6[l]
c6.$flags&2&&A.d(c6)
c6[l]=a2+b0
if(b0<=8)for(b1=0;b1<b0;++b1){a2=n+b1
a4=b+b1
if(!(a4>=0&&a4<p))return A.a(b7,a4)
a4=b7[a4]
if(!(a2>=0&&a2<o))return A.a(c6,a2)
c6[a2]=a4}else B.k.R(c6,n,a3,b7,b)
n=a3}else{a2=n+1
a3=a2+b0
if(a3>=b6)break
c6.$flags&2&&A.d(c6)
if(!(n>=0&&n<o))return A.a(c6,n)
c6[n]=(b0|2147483648)>>>0
if(b0<=8)for(b1=0;b1<b0;++b1){a4=a2+b1
a5=b+b1
if(!(a5>=0&&a5<p))return A.a(b7,a5)
a5=b7[a5]
if(!(a4>=0&&a4<o))return A.a(c6,a4)
c6[a4]=a5}else B.k.R(c6,a2,a3,b7,b)
l=n
n=a3
m=2}}}}}b2=c8?A.mY(r,q):B.a8
b3=j||n>=b5?-1:n
return new A.eY(b2.a,b2.b,b3)},
pI(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5
if(a7<=0||a7>a6.length||a9<0||b1<0||b2<0||b3<=0||b4<=0||b0<b1+b3||a9+(b2+b4-1)*b0+b1+b3>a8.length)return!1
s=b3*b4
r=a9+b2*b0+b1
if(b1===0&&b0===b3){for(q=a6.length,p=!b5,o=0,n=0;o<a7;){m=o+1
if(!(o>=0&&o<q))return A.a(a6,o)
l=a6[o]
k=l>>>30
j=l&1073741823
if(j<=0||j>s-n)return!1
i=r+n
if(k===0){if(p)A.fM(a8,i,j)
o=m}else if(k===1){if(m>=a7)return!1
o=m+1
if(!(m>=0&&m<q))return A.a(a6,m)
A.n_(a8,i,j,a6[m])}else if(k===2){if(j>a7-m)return!1
if(j<=8)for(h=a8.$flags|0,g=0;g<j;++g){f=i+g
e=m+g
if(!(e>=0&&e<q))return A.a(a6,e)
e=a6[e]
h&2&&A.d(a8)
if(!(f>=0&&f<a8.length))return A.a(a8,f)
a8[f]=e}else B.k.R(a8,i,i+j,a6,m)
o=m+j}else return!1
n+=j}return n===s}d=b0-b3
for(q=a6.length,i=r,o=0,c=0,b=0;o<a7;){m=o+1
if(!(o>=0&&o<q))return A.a(a6,o)
l=a6[o]
k=l>>>30
a=l&1073741823
if(a<=0||a>s-c)return!1
if(k===0){c+=a
if(b5){a0=b+a
if(a0<b3){i+=a
b=a0}else{a1=B.b.a4(a0,b3)
a2=a0-a1*b3
i+=a+a1*d
b=a2}}else while(a>0){a3=b3-b
a4=a<a3?a:a3
A.fM(a8,i,a4)
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}o=m}else if(k===1){if(m>=a7)return!1
o=m+1
if(!(m>=0&&m<q))return A.a(a6,m)
a5=a6[m]
c+=a
while(a>0){a3=b3-b
a4=a<a3?a:a3
A.n_(a8,i,a4,a5)
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}}else if(k===2){if(a>a7-m)return!1
c+=a
for(o=m;a>0;){a3=b3-b
a4=a<a3?a:a3
if(a4<=8)for(p=a8.$flags|0,g=0;g<a4;++g){h=i+g
f=o+g
if(!(f>=0&&f<q))return A.a(a6,f)
f=a6[f]
p&2&&A.d(a8)
if(!(h>=0&&h<a8.length))return A.a(a8,h)
a8[h]=f}else B.k.R(a8,i,i+a4,a6,o)
o+=a4
i+=a4
b+=a4
a-=a4
if(b===b3){i+=d
b=0}}}else return!1}return c===s},
pJ(a,b,c,d,e,f,g,h,i,j,k,l){if(b<=0||b>a.length||f<0||h<=0||i<=0||e<f+h)return!1
if(d+(g+i-1)*e+f+h<<2>>>0>c.length)return!1
if(j&&l>0)A.fL(c,d<<2>>>0,l)
return A.pF(a,b,c,d,e,f,g,h,i,j||k)},
pL(a,b,c,d,e,f,g,h,i,a0){var s,r,q,p,o,n,m,l,k,j
if(i&&a0>0)A.fL(b,c<<2>>>0,a0)
for(s=a.length,r=b.$flags|0,q=0,p=0;p<h;++p){o=c+(f+p)*d+e<<2>>>0
for(n=0;n<g;++n,q=m){m=q+1
if(!(q>=0&&q<s))return A.a(a,q)
l=a[q]
r&2&&A.d(b)
k=b.length
if(!(o<k))return A.a(b,o)
b[o]=l
j=o+1
if(!(j<k))return A.a(b,j)
b[j]=l>>>8
j=o+2
if(!(j<k))return A.a(b,j)
b[j]=l>>>16
j=o+3
if(!(j<k))return A.a(b,j)
b[j]=l>>>24
o+=4}}},
pF(a8,a9,b0,b1,b2,b3,b4,b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=b5*b6,a7=b1+b4*b2+b3
if(b3===0&&b2===b5){for(s=a8.length,r=!b7,q=b0.$flags|0,p=0,o=0;p<a9;){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
m=a8[p]
l=m>>>30
k=m&1073741823
if(k<=0||k>a6-o)return!1
j=a7+o<<2>>>0
if(l===0){if(r)A.fL(b0,j,k<<2>>>0)
p=n}else if(l===1){if(n>=a9)return!1
p=n+1
if(!(n>=0&&n<s))return A.a(a8,n)
A.mZ(b0,j,k,a8[n])}else if(l===2){if(k>a9-n)return!1
i=n+k
for(h=j,p=n;p<i;p=n){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
g=a8[p]
q&2&&A.d(b0)
f=b0.length
if(!(h<f))return A.a(b0,h)
b0[h]=g
e=h+1
if(!(e<f))return A.a(b0,e)
b0[e]=g>>>8
e=h+2
if(!(e<f))return A.a(b0,e)
b0[e]=g>>>16
e=h+3
if(!(e<f))return A.a(b0,e)
b0[e]=g>>>24
h+=4}}else return!1
o+=k}return o===a6}d=b2-b5<<2>>>0
j=a7<<2>>>0
for(s=a8.length,r=b0.$flags|0,p=0,c=0,b=0;p<a9;){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
m=a8[p]
l=m>>>30
a=m&1073741823
if(a<=0||a>a6-c)return!1
if(l===0){c+=a
if(b7){a0=b+a
q=a<<2>>>0
if(a0<b5){j+=q
b=a0}else{a1=B.b.a4(a0,b5)
a2=a0-a1*b5
j+=q+a1*d
b=a2}}else while(a>0){a3=b5-b
a4=a<a3?a:a3
q=a4<<2>>>0
A.fL(b0,j,q)
j+=q
b+=a4
a-=a4
if(b===b5){j+=d
b=0}}p=n}else if(l===1){if(n>=a9)return!1
p=n+1
if(!(n>=0&&n<s))return A.a(a8,n)
a5=a8[n]
c+=a
while(a>0){a3=b5-b
a4=a<a3?a:a3
A.mZ(b0,j,a4,a5)
j+=a4<<2>>>0
b+=a4
a-=a4
if(b===b5){j+=d
b=0}}}else if(l===2){if(a>a9-n)return!1
c+=a
for(p=n;a>0;){a3=b5-b
a4=a<a3?a:a3
i=p+a4
for(;p<i;p=n){n=p+1
if(!(p>=0&&p<s))return A.a(a8,p)
g=a8[p]
r&2&&A.d(b0)
q=b0.length
if(!(j>=0&&j<q))return A.a(b0,j)
b0[j]=g
f=j+1
if(!(f<q))return A.a(b0,f)
b0[f]=g>>>8
f=j+2
if(!(f<q))return A.a(b0,f)
b0[f]=g>>>16
f=j+3
if(!(f<q))return A.a(b0,f)
b0[f]=g>>>24
j+=4}b+=a4
a-=a4
if(b===b5){j+=d
b=0}}}else return!1}return c===a6},
ig:function ig(a,b,c){this.a=a
this.b=b
this.c=c},
ih:function ih(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bv(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d
while(a instanceof A.L)a=a.a
if(a instanceof A.M){s=a.c
if((s.y&8)===0){r=a7.f9(a9)
A.bx(s,b,c,a0,a1,a2,a3,a4,r,0)
q=r[0]
p=r[1]
o=r[2]
n=r[3]
m=r[4]
l=r[5]}else{l=a4
m=a3
n=a2
o=a1
p=a0
q=c}for(k=a.gal()-1,s=a9+1,j=t.n,i=t.j,h=t.u;k>=0;--k){g=a.a
A.bv(i.b(g)?J.O(h.a(g),k):j.a(g),b,q,p,o,n,m,l,a5,a6,a7,a8,s)}return}if(a instanceof A.bf){f=A.qV(a.a,a.b,b,A.lX(c,a0,a1,a2,a5),a7,a8,a9)
if(f!=null&&f.r>0)a6.aF(f,c,a0,a1,a2,a3,a4)
return}if(a instanceof A.aZ){s=a.a
j=s.length
if(j===0)return
i=a.b
if(i===1){for(k=0;k<s.length;++k)A.bv(s[k],b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9)
return}if(j===1){if(i===3||i===4)return
if(0>=j)return A.a(s,0)
A.bv(s[0],b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9)
return}if(a.gao())e=a7.jF(a,b,a8,a9)
else{e=A.dk(a7.x1,a9)
A.nF(a,b,A.lX(c,a0,a1,a2,a5),e,a7,a8,a9)}if(e.r>0)a6.aF(e,c,a0,a1,a2,a3,a4)
return}if(a.gao()){a6.aF(a7.dE(a,b),c,a0,a1,a2,a3,a4)
return}if(c===1&&a0===0&&a1===0&&a2===1&&a3===0&&a4===0)A.hp(a,b,a5,a6)
else{d=a7.gf3()
d.n(0)
A.hp(a,b,A.lX(c,a0,a1,a2,a5),d)
a6.aF(d,c,a0,a1,a2,a3,a4)}},
lX(a,b,c,d,e){var s=Math.max(a*a+b*b,c*c+d*d)
return s<=1e-12?e:e/s},
nO(a,b,c,d,e,f,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i=a.c,h=i.q(b),g=h.length/6|0
if(g===0)return
s=a.d
r=a.e
q=r.length
if(q!==0){p=i.b
o=p.a.a
n=p.e
if(!(n>=0&&n<o.length))return A.a(o,n)
if(b<=o[n]){m=B.a.gZ(r).a
s=m}else if(b>=p.gcV()){m=B.a.ga3(r).a
s=m}else{i=i.f
if(!(i<q))return A.a(r,i)
l=r[i]
k=l.a
j=l.b
m=k&&j
s=k}}else m=s
A.od(h,g,s,m,a.f,c,d,e,f,a0,a1,a2,a3,a4,!1)},
nF(a8,a9,b0,b1,b2,b3,b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7
b1.n(0)
s=a8.a
r=s.length
if(r===0)return
if(0>=r)return A.a(s,0)
r=b4+1
A.bv(s[0],a9,1,0,0,1,0,0,b0,b1,b2,b3,r)
if(s.length===1){s=a8.b
if(s===3||s===4)b1.n(0)
return}q=A.dk(b2.to,b4)
p=A.dk(b2.x2,b4)
o=b2.xr
if(o==null){n=new Float64Array(256)
m=new Float64Array(256)
l=new Float64Array(256)
k=new Float64Array(256)
j=new Float64Array(256)
i=new Float64Array(256)
h=new Uint16Array(256)
g=new Uint16Array(256)
f=new Int8Array(256)
e=new Uint8Array(256)
d=t.X
c=A.i([],d)
b=new Int32Array(256)
a=new Float64Array(256)
a0=A.i([],t.iP)
a1=new Float64Array(0)
a2=new Float64Array(0)
a3=new Float64Array(0)
a4=new Int32Array(0)
a5=new Int32Array(0)
a6=t.t
o=b2.xr=new A.i3(n,m,l,k,j,i,h,g,f,e,c,b,a,a0,a1,a2,a3,a4,a5,new Int32Array(0),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],d),A.i([],a6),A.i([],a6),A.i([],a6),A.i([],d))}for(n=a8.b,m=n!==3,l=n===4,k=n!==2,j=n===5,a7=1;a7<s.length;++a7){if(b1.r===0)i=!m||l
else i=!1
if(i)break
q.x=q.w=q.r=q.f=0
q.y=!1
A.bv(s[a7],a9,1,0,0,1,0,0,b0,q,b2,b3,r)
p.x=p.w=p.r=p.f=0
p.y=!1
if(!A.rN(b1,q,n,p,o)){if(!k||j)b1.aF(q,1,0,0,1,0,0)
continue}b1.x=b1.w=b1.r=b1.f=0
b1.y=!1
b1.aF(p,1,0,0,1,0,0)}},
qZ(a,b,c,d){var s
d.ag(!0)
s=new A.kf(d)
a.f5(b,s,s,new A.ke(d,c),d.gkk())},
hp(a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(a3 instanceof A.bY){a3.kw(a4,a5,a6)
return}if(a3 instanceof A.ao){A.nO(a3,a4,a5,a6,!1,1,0,0,1,0,0)
return}if(a3 instanceof A.bd){A.qZ(a3,a4,a5,a6)
return}if(a3 instanceof A.aK){s=a3.d.q(a4)
r=a3.e.q(a4)
q=s.length
if(0>=q)return A.a(s,0)
p=s[0]
if(1>=q)return A.a(s,1)
o=s[1]
q=r.length
if(0>=q)return A.a(r,0)
n=r[0]*0.5
if(1>=q)return A.a(r,1)
m=r[1]*0.5
if(a3.b){l=n*0.5522847498307936
k=m*0.5522847498307936
a6.ag(!0)
q=o-m
a6.A(p,q)
j=p+l
i=p+n
h=o-k
g=o+k
f=o+m
e=p-l
d=p-n
if(!a3.c){a6.a6(p,q,j,q,i,h,i,o,a5)
a6.a6(i,o,i,g,j,f,p,f,a5)
a6.a6(p,f,e,f,d,g,d,o,a5)
a6.a6(d,o,d,h,e,q,p,q,a5)}else{a6.a6(p,q,e,q,d,h,d,o,a5)
a6.a6(d,o,d,g,e,f,p,f,a5)
a6.a6(p,f,j,f,i,g,i,o,a5)
a6.a6(i,o,i,h,j,q,p,q,a5)}a6.ab()
return}q=a3.f.q(a4)
if(0>=q.length)return A.a(q,0)
c=B.d.L(q[0],0,Math.min(Math.abs(n),Math.abs(m)))
if(c<=0.0001){a6.ag(!0)
q=p+n
j=o-m
a6.A(q,j)
i=o+m
h=p-n
if(!a3.c){a6.A(q,i)
a6.A(h,i)
a6.A(h,j)}else{a6.A(h,j)
a6.A(h,i)
a6.A(q,i)}a6.ab()
return}b=c*0.5522847498307936
a6.ag(!0)
q=p+n
j=o-m
i=j+c
a6.A(q,i)
h=o+m
g=q-c
f=p-n
e=i-b
d=h-c
a=g+b
a0=f+c
if(!a3.c){a6.A(q,d)
a1=d+b
a6.a6(q,d,q,a1,a,h,g,h,a5)
a6.A(a0,h)
a2=a0-b
a6.a6(a0,h,a2,h,f,a1,f,d,a5)
a6.A(f,i)
a6.a6(f,i,f,e,a2,j,a0,j,a5)
a6.A(g,j)
a6.a6(g,j,a,j,q,e,q,i,a5)}else{a6.a6(q,i,q,e,a,j,g,j,a5)
a6.A(a0,j)
a1=a0-b
a6.a6(a0,j,a1,j,f,e,f,i,a5)
a6.A(f,d)
i=d+b
a6.a6(f,d,f,i,a1,h,a0,h,a5)
a6.A(g,h)
a6.a6(g,h,a,h,q,i,q,d,a5)}a6.ab()}},
qV(a,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a.a,b=c.length
if(a0>=b)return null
s=a.b.q(a1)
if(0>=s.length)return A.a(s,0)
r=B.d.L(s[0],0,100)/100
s=a.c.q(a1)
if(0>=s.length)return A.a(s,0)
q=B.d.L(s[0],0,100)/100
p=Math.abs(q-r)
if(p<0.000001)return null
if(!(a0<c.length))return A.a(c,a0)
o=c[a0]
n=A.dk(a3.rx,a4)
s=a4+1
A.bv(o,a1,1,0,0,1,0,0,a2,n,a3,s,a5)
if(p>=0.999999)return n
m=Math.min(r,q)
l=a.d.q(a1)
if(0>=l.length)return A.a(l,0)
k=B.d.aj(m+l[0]/360,1)
j=k+p
if(!a.e){i=A.nX(o,a1,a2,a3,n,s,a5)
h=0}else{g=a3.iS(a4,a,a1,a2)
if(g==null){g=a3.ic(a4,b+1)
g.$flags&2&&A.d(g)
m=g.length
if(0>=m)return A.a(g,0)
g[0]=0
for(f=0,e=0;e<b;){if(!(e<c.length))return A.a(c,e)
l=c[e]
f+=A.nX(l,a1,a2,a3,e===a0?n:null,s,a5);++e
if(!(e<m))return A.a(g,e)
g[e]=f}a3.jh(a4,a,a1,a2)}c=g.length
if(!(b<c))return A.a(g,b)
i=g[b]
if(!(a0<c))return A.a(g,a0)
h=g[a0]}d=A.dk(a3.ry,a4)
A.ob(n,k*i-h,Math.min(j,1)*i-h,d,a3.gcd())
if(j>1)A.ob(n,-h,(j-1)*i-h,d,a3.gcd())
return d},
nX(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j,i,h
if(a.gao()){s=d.iU(a)
if(s!=null)return s}r=A.bu()
if(e!=null)r.se5(e)
else{r.se5(A.dk(d.y1,f))
A.bv(a,b,1,0,0,1,0,0,c,r.a0(),d,f,g)}q=0
p=0
for(;;){o=r.b
if(o===r)A.k(A.v(""))
if(!(p<o.r))break
A:{n=o.c
if(!(p<n.length))return A.a(n,p)
m=n[p]
o=o.d
if(!(p<o.length))return A.a(o,p)
l=o[p]
if(l-m<2)break A
for(k=m+1;k<l;++k){o=r.b
if(o===r)A.k(A.v(""))
n=o.a
j=n.length
if(!(k>=0&&k<j))return A.a(n,k)
i=n[k]
h=k-1
if(!(h>=0&&h<j))return A.a(n,h)
n=i-n[h]
o=o.b
j=o.length
if(!(k<j))return A.a(o,k)
i=o[k]
if(!(h<j))return A.a(o,h)
o=i-o[h]
q+=Math.sqrt(n*n+o*o)}o=r.b
if(o===r)A.k(A.v(""))
n=o.e
if(!(p<n.length))return A.a(n,p)
if(n[p]===1){n=o.a
j=n.length
if(!(m>=0&&m<j))return A.a(n,m)
i=n[m]
h=l-1
if(!(h>=0&&h<j))return A.a(n,h)
n=i-n[h]
o=o.b
j=o.length
if(!(m<j))return A.a(o,m)
i=o[m]
if(!(h<j))return A.a(o,h)
o=i-o[h]
q+=Math.sqrt(n*n+o*o)}}++p}if(a.gao()){o=d.cK
o.H(0,a)
if(o.a>=256)o.H(0,new A.ag(o,o.$ti.i("ag<1>")).gZ(0))
n=d.k1
n.toString
o.j(0,a,new A.at(n,q,t.hN))}return q},
nG(a,b,c,d,e){var s,r,q,p,o,n=b.a,m=n.length,l=b.c
for(s=0,r=0;r<m;++r){q=(r&1)===0?0.01:0.1
if(!(r<n.length))return A.a(n,r)
p=n[r].q(c)
if(0>=p.length)return A.a(p,0)
o=Math.max(q,p[0])
l.$flags&2&&A.d(l)
if(!(r<l.length))return A.a(l,r)
l[r]=o
s+=o}if(s<=0)return
n=b.b.q(c)
if(0>=n.length)return A.a(n,0)
A.rU(a,l,s,n[0],d,e)},
fE(a,b,c,d,e,f){var s=e==null?new A.f():e
return new A.dg(c,s,f,a,b,a.b)},
pq(a,b,c,d,e){var s,r,q,p=null,o=b.c||b.b.gbh()?new A.hc(A.i([],t.hr),A.B(t.ia,t.nC),A.i([],t.s),new A.Z(t.kP)):p,n=b.b,m=A.eJ(b,A.nK(e,n))
m.k7(a,o,p)
if(o!=null){o.a!==$&&A.to()
o.a=m
o.e.n(0)}n=n.gbh()?o.hf(b,e):m
if(!0)s=B.K
else{s=[]
for(r=new A.aR(p,A.a7(null).i("aR<1,2>")).gG(0);r.u();){q=r.d
s.push(new A.e_(q.a,q.b))}s=A.cG(s,t.fn)}return A.fE(n,s,d,e,o,p)},
mP(a,b,c,d,e){var s,r,q,p,o,n=null,m=A.ti(a),l=!b.c,k=!l||b.b.gbh()||m?n:A.rF(a,b)
if(k!=null){if(e==null)return k
return A.fE(k.gbN(),B.K,d,e,n,n)}l=!(!l||b.b.gbh())&&!m
s=new Float32Array(256)
r=new Float64Array(64)
q=a.length
p=new A.jH(a,q,l,s,r,A.B(t.S,t.K),new DataView(new ArrayBuffer(8)))
if(q>=3&&a[0]===239&&a[1]===187&&a[2]===191)p.d=3
p.D()
o=p.aT(n)
p.D()
l=p.d
if(l!==q)A.k(A.r("Unexpected trailing character at "+l,n,n))
if(!t.P.b(o))A.k(B.ar)
l=$.mq()
l.$ti.i("1?").a(m)
l.a.set(o,m)
return A.pq(o,b,!1,d,e)},
dk(a,b){var s
if(a.length<=b)B.a.sl(a,b+1)
if(!(b<a.length))return A.a(a,b)
s=a[b]
if(s==null){s=A.cd(32,512)
B.a.j(a,b,s)}s.n(0)
return s},
er(a){var s,r,q
if(a.length>2)B.a.sl(a,2)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.a9)(a),++r){q=a[r]
if(q!=null)q.a_()}},
br(a,b){var s
if(a.length<=b)B.a.sl(a,b+1)
if(!(b<a.length))return A.a(a,b)
s=a[b]
if(s==null){s=new A.cI(2048)
s.bM(2048)
s=new A.aT(s)
B.a.j(a,b,s)}s.n(0)
return s},
lE(a){var s,r,q
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.a9)(a),++r){q=a[r]
if(q!=null)q.a.a2()}B.a.n(a)},
mX(a,b){var s,r=a*16777619,q=b.length
for(s=0;s<q;++s)r=(r*16777619^B.d.ga1(b[s]))&1073741823
return r},
m_(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Raster output is too small"
if(d<0||a0<0||d>65535||a0>65535)throw A.b(A.a0("Raster dimensions "+d+"x"+a0+" must be in 0..65535",f))
s=d
r=d*a0
if(s>=d)n=a0>0&&s>B.b.a4(c.gt().length,a0)
else n=!0
if(n)throw A.b(A.a0(e,f))
m=s*a0
if(m>c.gt().length)throw A.b(A.a0(e,f))
a1.ay=0/0
a1.at=a
a1.cx=d
a1.cy=a0
a1.ax=null
a1.CW=s
n=a1.a
l=n.c
k=!1
if(l)if(n.b)if(d>0)if(a0>0)if(d<=4096)if(a0<=4096){j=a.c
j===$&&A.J()
if(j>0){k=a.d
k===$&&A.J()
k=k>0}}if(k)if(!n.as&&l){n.as=!0
n.gbE()
n.ax=null}if(n.b)A.cv(c,m)
else A.cf(c.gt(),m)
l=!0
if(d>0)if(a0>0){k=a.c
k===$&&A.J()
if(!(k<=0)){l=a.d
l===$&&A.J()
l=l<=0}}if(l)return
l=a.c
l===$&&A.J()
q=d/l
l=a.d
l===$&&A.J()
p=a0/l
o=a1.k1
a1.k1=a
a1.iz(r)
try{A.km(a,b,255,c,0,0,s,0,0,d,a0,q,0,0,p,0,0,f,a1,0,!0,n.b)
if(a1.r)a1.iQ()
i=Math.max(r,a1.c_)
a1.c_=0
h=i<=65536&&!n.z
n.z=!1
if(h){if(++a1.cI>=16){a1.cI=0
a1.l4()}}else a1.cI=0}catch(g){a1.bu()
throw g}finally{if(a1.r){a1.r=!1
a1.y=null}a1.k1=o
if(o==null)a1.eV()}},
km(k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4=null
if(l2>=l4||l3>=l5||k7<=0)return
h7=k5.k3
s=h7==null?k5.k3=A.qd(k5):h7
r=s.r
if(r===0)return
q=m6?k8:k4
if((Math.abs(l7)>=1e-9||Math.abs(l8)>=1e-9)&&s.at.length!==0){p=m3.aG
o=k5.ax
if(o)m3.aG=m3.ds(k5.x.length)
else m3.aG=null
try{n=k5.x
for(m=n.length-1;m>=0;--m){h8=n
h9=m
if(!(h9>=0&&h9<h8.length))return A.a(h8,h9)
l=h8[h9]
if(!l.ch){h8=l
if(!h8.e)h8=(h8.b!=null||h8.f!=null)&&k6>=h8.c&&k6<h8.d
else h8=!1
h8=!h8}else h8=!0
if(h8)continue
A.lZ(l,k6,k7,k8,q,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6)}}finally{if(o)--m3.cQ
m3.aG=p}return}k=s.a>0
j=k?m3.ds(s.a):k4
i=m3.aG
h=s.cx&&k5.ax
g=h?m3.ds(k5.x.length):k4
f=s.w
e=s.x
d=s.y
c=s.z
b=s.Q
a=s.as
a0=s.at
a1=s.ax
a2=s.ay
a3=s.CW
a4=m3.kp
a5=m3.kq
a6=m3.kr
a7=m3.ks
try{a8=s.cy.length>=3?s.ku(k6):-1
a9=s.dx
if(a8<0)i0=0
else{h8=s.db
h9=a8
if(!(h9>=0&&h9<h8.length))return A.a(h8,h9)
i0=h8[h9]}b0=i0
if(a8<0)i1=2
else{h8=s.db
h9=a8+1
if(!(h9>=0&&h9<h8.length))return A.a(h8,h9)
i1=h8[h9]}b1=i1
for(b2=b0,h8=m4+1;b2<b1;b2+=2){if(a8<0)i2=0
else{h9=a9
i3=b2
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i2=h9[i3]}b3=i2
if(a8<0)i4=r
else{h9=a9
i3=b2+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i4=h9[i3]}b4=i4
b5=k6
b6=k7
b7=k7
b8=l2
b9=l3
c0=l4
c1=l5
c2=b3
A:while(c2<b4){c3=c2*4
h9=f
i3=c3+3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c4=h9[i3]
switch(c4&7){case 0:h9=f
i3=c3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c5=h9[i3]
h9=b5
i3=e
i5=c5
if(!(i5>=0&&i5<i3.length))return A.a(i3,i5)
if(!(h9<i3[i5])){h9=b5
i3=d
i5=c5
if(!(i5>=0&&i5<i3.length))return A.a(i3,i5)
i5=h9>=i3[i5]
h9=i5}else h9=!0
if(h9){h9=f
i3=c3+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c2=h9[i3]
continue A}c6=c4>>>3
if((c6&1)!==0){h9=c
i3=c5
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i3=h9[i3].q(b5)
if(0>=i3.length)return A.a(i3,0)
c7=A.aV(i3[0])
b7=B.b.L(B.d.I(b6*c7/100),0,255)}else{h9=f
i3=c3+2
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c8=h9[i3]
b7=c8===255?b6:B.b.L(B.d.I(b6*c8/255),0,255)}if(b7===0){h9=f
i3=c3+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c2=h9[i3]
continue A}++c2
break
case 1:h9=f
i3=c3+2
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c9=h9[i3]
i3=a4
h9=c9
i5=b7
i3.$flags&2&&A.d(i3)
if(!(h9>=0&&h9<65))return A.a(i3,h9)
i3[h9]=i5
i5=b
h9=f
i3=c3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i3=h9[i3]
if(!(i3>=0&&i3<i5.length))return A.a(i5,i3)
i3=i5[i3].q(b5)
if(0>=i3.length)return A.a(i3,0)
d0=A.aV(i3[0])
b7=B.b.L(B.d.V(b7*d0/100),0,255)
if(b7===0){h9=a4
i3=c9
if(!(i3>=0&&i3<65))return A.a(h9,i3)
b7=h9[i3]
i3=f
h9=c3+1
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
c2=i3[h9]
continue A}++c2
break
case 2:h9=a4
i3=f
i5=c3
if(!(i5>=0&&i5<i3.length))return A.a(i3,i5)
i5=i3[i5]
if(!(i5>=0&&i5<65))return A.a(h9,i5)
b7=h9[i5];++c2
break
case 3:h9=f
i3=c3+2
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
d1=h9[i3]
if(d1===255)i6=b7
else{i7=b7*d1+128
i6=B.b.K(i7+B.b.K(i7,8),8)}d2=i6
if(d2!==0){h9=f
i3=c3+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
d3=h9[i3]
d4=null
d5=null
d6=null
d7=null
d8=null
d9=null
if(d3<0){d4=l6
d5=l7
d6=l8
d7=l9
d8=m0
d9=m1}else{h9=j
h9.toString
e0=s.dc(d3,k6,l6,l7,l8,l9,m0,m1,h9)
e1=j.a
h9=e1
i3=e0
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
d4=h9[i3]
i3=e1
h9=e0+1
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
d5=i3[h9]
h9=e1
i3=e0+2
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
d6=h9[i3]
i3=e1
h9=e0+3
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
d7=i3[h9]
h9=e1
i3=e0+4
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
d8=h9[i3]
i3=e1
h9=e0+5
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
d9=i3[h9]}e2=m5&&(c4>>>3&1)!==0
h9=a1
i3=f
i5=c3
if(!(i5>=0&&i5<i3.length))return A.a(i3,i5)
i5=i3[i5]
if(!(i5>=0&&i5<h9.length))return A.a(h9,i5)
A.o_(h9[i5],b5,d2,k8,k9,l0,l1,b8,b9,c0,c1,d4,d5,d6,d7,d8,d9,m2,m3,e2,m6,0)}++c2
break
case 5:h9=f
i3=c3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
e3=h9[i3]
e4=e3*6
i3=a
h9=e4
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
e5=i3[h9]
h9=a
i3=e4+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
e6=h9[i3]
if(b5<e5||b5>=e6){h9=f
i3=c3+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c2=h9[i3]
continue A}e7=c4>>>3
e8=(e7&1)!==0
e9=e7>>>1&127
f0=e7>>>8
f1=null
if(e8){h9=a0
i3=e3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i3=h9[i3].q(b5)
if(0>=i3.length)return A.a(i3,0)
f2=A.aV(i3[0])
f1=B.b.L(B.d.I(b6*f2/100),0,255)}else f1=f0===255?b6:B.b.L(B.d.I(b6*f0/255),0,255)
if(f1===0){h9=f
i3=c3+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c2=h9[i3]
continue A}h9=a
i3=e4+4
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
f3=h9[i3]
i3=a
h9=e4+5
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
f4=i3[h9]
h9=f
i3=c3+2
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
f5=h9[i3]
f6=null
f7=null
f8=null
f9=null
if(f5<0){f6=l6
f7=l9
f8=m0
f9=m1}else{h9=j
h9.toString
g0=s.dc(f5,k6,l6,l7,l8,l9,m0,m1,h9)
g1=j.a
h9=g1
i3=g0
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
f6=h9[i3]
i3=g1
h9=g0+3
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
f7=i3[h9]
h9=g1
i3=g0+4
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
f8=h9[i3]
i3=g1
h9=g0+5
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
f9=i3[h9]}h9=f6
if(typeof h9!=="number")return h9.b2()
if(h9>=0)i8=f8
else{h9=f6
if(typeof h9!=="number")return h9.aX()
i3=f8
if(typeof i3!=="number")return A.P(i3)
i8=h9*f3+i3}g2=i8
h9=f6
if(typeof h9!=="number")return h9.b2()
if(h9>=0){h9=f6
if(typeof h9!=="number")return h9.aX()
i3=f8
if(typeof i3!=="number")return A.P(i3)
i9=h9*f3+i3}else i9=f8
g3=i9
h9=f7
if(typeof h9!=="number")return h9.b2()
if(h9>=0)j0=f9
else{h9=f7
if(typeof h9!=="number")return h9.aX()
i3=f9
if(typeof i3!=="number")return A.P(i3)
j0=h9*f4+i3}g4=j0
h9=f7
if(typeof h9!=="number")return h9.b2()
if(h9>=0){h9=f7
if(typeof h9!=="number")return h9.aX()
i3=f9
if(typeof i3!=="number")return A.P(i3)
j1=h9*f4+i3}else j1=f9
g5=j1
g6=A.a3(g2,b8,c0,0)
g7=A.a2(g3,b8,c0,0)
g8=A.a3(g4,b9,c1,0)
g9=A.a2(g5,b9,c1,0)
if(g6>=g7||g8>=g9){h9=f
i3=c3+1
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
c2=h9[i3]
continue A}h9=a5
i3=e9
i5=b5
h9.$flags&2&&A.d(h9)
if(!(i3<32))return A.a(h9,i3)
h9[i3]=i5
i5=a6
i3=e9
h9=b6
i5.$flags&2&&A.d(i5)
if(!(i3<32))return A.a(i5,i3)
i5[i3]=h9
h0=e9*4
h9=a7
i3=h0
i5=b8
h9.$flags&2&&A.d(h9)
if(!(i3<128))return A.a(h9,i3)
h9[i3]=i5
i5=a7
i3=h0+1
h9=b9
i5.$flags&2&&A.d(i5)
if(!(i3<128))return A.a(i5,i3)
i5[i3]=h9
h9=a7
i3=h0+2
i5=c0
h9.$flags&2&&A.d(h9)
if(!(i3<128))return A.a(h9,i3)
h9[i3]=i5
i5=a7
i3=h0+3
h9=c1
i5.$flags&2&&A.d(i5)
if(!(i3<128))return A.a(i5,i3)
i5[i3]=h9
b8=g6
b9=g8
c0=g7
c1=g9
h9=b5
i3=a
i5=e4+2
if(!(i5>=0&&i5<i3.length))return A.a(i3,i5)
i5=i3[i5]
i3=a
j2=e4+3
if(!(j2>=0&&j2<i3.length))return A.a(i3,j2)
b5=(h9-i5)*i3[j2]
b6=f1
b7=f1;++c2
break
case 6:h9=f
i3=c3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
h1=h9[i3]
i3=a5
h9=h1
if(!(h9>=0&&h9<32))return A.a(i3,h9)
b5=i3[h9]
h9=a6
i3=h1
if(!(i3>=0&&i3<32))return A.a(h9,i3)
b6=h9[i3]
b7=b6
h2=h1*4
i3=a7
h9=h2
if(!(h9>=0&&h9<128))return A.a(i3,h9)
b8=i3[h9]
h9=a7
i3=h2+1
if(!(i3>=0&&i3<128))return A.a(h9,i3)
b9=h9[i3]
i3=a7
h9=h2+2
if(!(h9>=0&&h9<128))return A.a(i3,h9)
c0=i3[h9]
h9=a7
i3=h2+3
if(!(i3>=0&&i3<128))return A.a(h9,i3)
c1=h9[i3];++c2
break
case 4:h9=f
i3=c3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
h3=h9[i3]
i3=a3
h9=h3
if(!(h9>=0&&h9<i3.length))return A.a(i3,h9)
h4=i3[h9]
if(h4>=0){h9=j
h9.toString
h5=s.dc(h4,k6,l6,l7,l8,l9,m0,m1,h9)
h6=j.a
m3.aG=null
h9=a2
i3=h3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i3=h9[i3]
h9=b5
i5=b6
j2=b8
j3=b9
j4=c0
j5=c1
j6=h6
j7=h5
if(!(j7>=0&&j7<j6.length))return A.a(j6,j7)
j7=j6[j7]
j6=h6
j8=h5+1
if(!(j8>=0&&j8<j6.length))return A.a(j6,j8)
j8=j6[j8]
j6=h6
j9=h5+2
if(!(j9>=0&&j9<j6.length))return A.a(j6,j9)
j9=j6[j9]
j6=h6
k0=h5+3
if(!(k0>=0&&k0<j6.length))return A.a(j6,k0)
k0=j6[k0]
j6=h6
k1=h5+4
if(!(k1>=0&&k1<j6.length))return A.a(j6,k1)
k1=j6[k1]
j6=h6
k2=h5+5
if(!(k2>=0&&k2<j6.length))return A.a(j6,k2)
k2=j6[k2]
if(m5){j6=s.c
k3=h4
if(!(k3>=0&&k3<j6.length))return A.a(j6,k3)
k3=(j6[k3]&2)!==0
j6=k3}else j6=!1
A.lZ(i3,h9,i5,k8,q,k9,l0,l1,j2,j3,j4,j5,j7,j8,j9,k0,k1,k2,m2,m3,h8,j6,m6)}else{if(g!=null){h9=s.ch
i3=h3
if(!(i3>=0&&i3<h9.length))return A.a(h9,i3)
i3=h9[i3]===k5
h9=i3}else h9=!1
m3.aG=h9?g:k4
i3=a2
i5=h3
if(!(i5>=0&&i5<i3.length))return A.a(i3,i5)
A.lZ(i3[i5],b5,b6,k8,q,k9,l0,l1,b8,b9,c0,c1,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6)}++c2
break
default:++c2}}}}finally{if(h)--m3.cQ
if(k)--m3.cQ
m3.aG=i}},
lZ(b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null
if(!b1.cW(b2))return
if(d0.r&&b4===d0.y)d0.aR()
if(b1.hu(b2,b3)===0)return
s=b1.ay
r=b1.Q
q=b1.y
p=q===2||q===4
o=b1.ax?255:b3
n=s!=null
m=n&&s.cW(b2)&&s.hu(b2,o)>0
if(n&&!m&&!p)return
if(!m){if(r===0)A.d0(b1,b2,b3,b4,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,0,!0,!1,!1,!1,!0)
else{l=d0.aK
if(b1.aP(b2,l,d0.aL)){k=A.a3(A.bj(l,c3,c5,c7),b9,c1,-1)
j=A.a3(A.bk(l,c4,c6,c8),c0,c2,-1)
i=A.a2(A.bh(l,c3,c5,c7),b9,c1,1)
h=A.a2(A.bi(l,c4,c6,c8),c0,c2,1)
g=i-k
f=h-j
if(g>0&&f>0){if(b1.f==null){q=b1.b
e=q==null?b0:q.gex()}else e=b0
q=!1
if(e!=null){n=e.w
if(n!=null){if(b5!=null){q=$.q
q=q!=null&&!n.ge7()}}else q=!0}if(q){A.d0(b1,b2,b3,b4,b6,b7,b8,k,j,i,h,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,r,!0,!1,!1,!1,!0)
return}q=g*f
d=d0.b3(d1*2,q)
if(d3)A.cv(d,q)
else A.cf(d.gt(),q)
A.d0(b1,b2,b3,d,k,j,g,k,j,i,h,c3,c4,c5,c6,c7,c8,c9,d0,d1+1,d2,d3,0,!0,!0,!1,!1,!0)
if(!(b5!=null&&A.og(b5,(j-b7)*b8+k-b6,b8,d,g,f,r)))A.nb(b4.gt(),k-b6,j-b7,b8,d.gt(),0,0,g,g,f,r,255)}}}return}c=q===3||q===4
b=d0.aK
q=d0.aL
if(!b1.aP(b2,b,q))return
a=A.a3(A.bj(b,c3,c5,c7),b9,c1,-1)
a0=A.a3(A.bk(b,c4,c6,c8),c0,c2,-1)
a1=A.a2(A.bh(b,c3,c5,c7),b9,c1,1)
a2=A.a2(A.bi(b,c4,c6,c8),c0,c2,1)
if(a>=a1||a0>=a2)return
if(s.aP(b2,b,q)){a3=A.a3(A.bj(b,c3,c5,c7),a,a1,-1)
a4=A.a3(A.bk(b,c4,c6,c8),a0,a2,-1)
a5=A.a2(A.bh(b,c3,c5,c7),a,a1,1)
a6=A.a2(A.bi(b,c4,c6,c8),a0,a2,1)}else{a6=c0
a5=b9
a4=a6
a3=a5}a7=a3<a5&&a4<a6
if(!p&&!a7)return
if(p&&!a7&&r===0&&c9==null){A.d0(b1,b2,b3,b4,b6,b7,b8,a,a0,a1,a2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,0,!0,!1,!1,!1,!0)
return}k=p?a:a3
j=p?a0:a4
i=p?a1:a5
h=p?a2:a6
g=i-k
f=h-j
a8=g*f
q=d1*2
d=d0.b3(q,a8)
if(d3)A.cv(d,a8)
else A.cf(d.gt(),a8)
n=d1+1
A.d0(b1,b2,b3,d,k,j,g,k,j,i,h,c3,c4,c5,c6,c7,c8,b0,d0,n,d2,d3,0,!0,!0,!1,!1,!0)
a9=d0.b3(q+1,a8)
if(d3)A.cv(a9,a8)
else A.cf(a9.gt(),a8)
if(a7)A.d0(s,b2,o,a9,k,j,g,a3,a4,a5,a6,c3,c4,c5,c6,c7,c8,b0,d0,n,d2,d3,0,!0,!0,!c,!1,!0)
if(c9!=null)A.rR(b4.gt(),b6,b7,b8,d.gt(),a9.gt(),g,f,k,j,p,c,r,c9)
else if(r===0&&d3&&A.td(b4,b6,b7,b8,d,a9,g,f,k,j,p,c))++d0.a.y
else A.rQ(b4.gt(),b6,b7,b8,d.gt(),a9.gt(),g,f,k,j,p,c,r)},
bj(a,b,c,d){var s=b>=0?a[0]:a[2],r=c>=0?a[1]:a[3]
return b*s+c*r+d},
bk(a,b,c,d){var s=b>=0?a[0]:a[2],r=c>=0?a[1]:a[3]
return b*s+c*r+d},
bh(a,b,c,d){var s=b>=0?a[2]:a[0],r=c>=0?a[3]:a[1]
return b*s+c*r+d},
bi(a,b,c,d){var s=b>=0?a[2]:a[0],r=c>=0?a[3]:a[1]
return b*s+c*r+d},
a3(a,b,c,d){var s,r
if(isNaN(a)||a<=b-d)return b
if(a>=c-d)return c
s=B.d.b0(a)+d
if(s<b)r=b
else r=s>c?c:s
return r},
a2(a,b,c,d){var s,r
if(isNaN(a)||a<=b-d)return b
if(a>=c-d)return c
s=B.d.bz(a)+d
if(s<b)r=b
else r=s>c?c:s
return r},
bx(a,b,c,d,e,f,g,h,a0,a1){var s,r,q,p,o,n,m,l,k,j,i=a.y
if((i&8)!==0){a0.$flags&2&&A.d(a0)
i=a0.length
if(!(a1>=0&&a1<i))return A.a(a0,a1)
a0[a1]=c
s=a1+1
if(!(s<i))return A.a(a0,s)
a0[s]=d
s=a1+2
if(!(s<i))return A.a(a0,s)
a0[s]=e
s=a1+3
if(!(s<i))return A.a(a0,s)
a0[s]=f
s=a1+4
if(!(s<i))return A.a(a0,s)
a0[s]=g
s=a1+5
if(!(s<i))return A.a(a0,s)
a0[s]=h
return}if((i&2)!==0){a.df(b)
r=a.Q
q=a.as
a0.$flags&2&&A.d(a0)
i=a0.length
if(!(a1>=0&&a1<i))return A.a(a0,a1)
a0[a1]=c
s=a1+1
if(!(s<i))return A.a(a0,s)
a0[s]=d
s=a1+2
if(!(s<i))return A.a(a0,s)
a0[s]=e
s=a1+3
if(!(s<i))return A.a(a0,s)
a0[s]=f
s=a1+4
if(!(s<i))return A.a(a0,s)
a0[s]=g+c*r+e*q
s=a1+5
if(!(s<i))return A.a(a0,s)
a0[s]=h+d*r+f*q
return}p=a.ee(b)
o=p[0]
n=p[1]
m=p[2]
l=p[3]
k=p[4]
j=p[5]
a0.$flags&2&&A.d(a0)
i=a0.length
if(!(a1>=0&&a1<i))return A.a(a0,a1)
a0[a1]=c*o+e*n
s=a1+1
if(!(s<i))return A.a(a0,s)
a0[s]=d*o+f*n
s=a1+2
if(!(s<i))return A.a(a0,s)
a0[s]=c*m+e*l
s=a1+3
if(!(s<i))return A.a(a0,s)
a0[s]=d*m+f*l
s=a1+4
if(!(s<i))return A.a(a0,s)
a0[s]=c*k+e*j+g
s=a1+5
if(!(s<i))return A.a(a0,s)
a0[s]=d*k+f*j+h},
qQ(a,b,c,d,e,f,g,h,a0,a1){var s,r,q,p,o,n,m,l,k,j=a0.aG,i=a0.hx
for(s=a.db,r=j!=null,q=0;s!=null;s=s.db,q=l){if(r){p=j.b
o=s.cx
if(!(o<p.length))return A.a(p,o)
o=p[o]===j.c
p=o}else p=!1
if(p){n=s.cx*6
m=j.a
p=m.length
if(!(n<p))return A.a(m,n)
c=m[n]
o=n+1
if(!(o<p))return A.a(m,o)
d=m[o]
o=n+2
if(!(o<p))return A.a(m,o)
e=m[o]
o=n+3
if(!(o<p))return A.a(m,o)
f=m[o]
o=n+4
if(!(o<p))return A.a(m,o)
g=m[o]
o=n+5
if(!(o<p))return A.a(m,o)
h=m[o]
break}if(q===i.length)B.a.k(i,null)
l=q+1
B.a.j(i,q,s)}while(q>0){--q
if(!(q<i.length))return A.a(i,q)
p=i[q]
p.toString
B.a.j(i,q,null)
A.bx(p.a,b,c,d,e,f,g,h,a1,0)
c=a1[0]
d=a1[1]
e=a1[2]
f=a1[3]
g=a1[4]
h=a1[5]
if(r){p=p.cx
n=p*6
m=j.a
m.$flags&2&&A.d(m)
o=m.length
if(!(n<o))return A.a(m,n)
m[n]=c
k=n+1
if(!(k<o))return A.a(m,k)
m[k]=d
k=n+2
if(!(k<o))return A.a(m,k)
m[k]=e
k=n+3
if(!(k<o))return A.a(m,k)
m[k]=f
k=n+4
if(!(k<o))return A.a(m,k)
m[k]=g
k=n+5
if(!(k<o))return A.a(m,k)
m[k]=h
k=j.b
o=j.c
k.$flags&2&&A.d(k)
if(!(p<k.length))return A.a(k,p)
k[p]=o}}A.bx(a.a,b,c,d,e,f,g,h,a1,0)},
d0(l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1,o2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4=null
if(!l5.cW(l6))return
g=n6?l8:l4
f=o1?255:l5.hG(l6,l7)
e=n8?l5.c6(l6):255
if(f===0||e===0)return
if(!o1)d=o0&&f===255&&e===255
else d=!0
c=d?l4:l5.as
if(c!=null){b=n3.aK
if(!l5.aP(l6,b,n3.aL))return
d=m2-65537
a=m4+65537
a0=A.a3(A.bj(b,m6,m8,n0),d,a,-1)
a1=m3-65537
a2=m5+65537
a3=A.a3(A.bk(b,m7,m9,n1),a1,a2,-1)
a4=A.a2(A.bh(b,m6,m8,n0),d,a,1)
a5=A.a2(A.bi(b,m7,m9,n1),a1,a2,1)
a6=Math.max(a0,m2)
a7=Math.max(a3,m3)
a8=Math.min(a4,m4)
a9=Math.min(a5,m5)
if(a6>=a8||a7>=a9)return
d=c.a
a=c.b
b0=m6*d+m8*a
b1=m7*d+m9*a
b2=isFinite(b0)?B.d.L(b0,-65537,65537):0
b3=isFinite(b1)?B.d.L(b1,-65537,65537):0
b4=B.d.V(b2*256)
b5=B.d.V(b3*256)
d=-b4
b6=B.b.bH(B.b.K(d,8),32)
a=-b5
b7=B.b.bH(B.b.K(a,8),32)
b8=d&255
b9=a&255
c0=Math.min(a6,a6+b6)
c1=Math.min(a7,a7+b7)
d=b8===0?0:1
c2=Math.max(a8,a8+b6+d)
d=b9===0?0:1
c3=Math.max(a9,a9+b7+d)
c4=Math.min(a6,Math.max(a0,c0))
c5=Math.min(a7,Math.max(a3,c1))
c6=Math.max(a8,Math.min(a4,c2))
c7=Math.max(a9,Math.min(a5,c3))
if(c6-c4>65535){c4=Math.max(c4,a8-65535)
c6=Math.min(c6,c4+65535)}if(c7-c5>65535){c5=Math.max(c5,a9-65535)
c7=Math.min(c7,c5+65535)}if(c4>=0&&c6>65535)c6=65535
if(c5>=0&&c7>65535)c7=65535
if((c6-c4)*(c7-c5)>16777216){c7=a9
c6=a8
c5=a7
c4=a6}s=c4<0?-c4:0
r=c5<0?-c5:0
q=c4+s
p=c5+r
o=c6+s
n=c7+r
m=n9&&n2==null&&s===0&&r===0&&c4===a6&&c5===a7&&c6===a8&&c7===a9
c8=o-q
c9=n-p
l=m?l8:n3.b3(n4*2,c8*c9)
k=m?l9:q
j=m?m0:p
d0=m?l9:c4
d1=m?m0:c5
i=m?m1:c8
if(!m){d=c8*c9
if(n3.a.b)A.cv(l,d)
else A.cf(l.gt(),d)}h=n3.aG
n3.aG=null
try{d=m?n4:n4+1
a=m?n6:n3.a.b
A.d0(l5,l6,255,l,k,j,i,q,p,o,n,m6,m7,m8,m9,n0+s,n1+r,l4,n3,d,n5,a,0,!1,!1,!1,!0,!0)}finally{n3.aG=h}d2=A.aF(f*e)
if(!o0)d3=b4===0&&b5===0
else d3=!0
d=!1
if(!d3)if(n2==null)if(n7===0)if(g!=null)if(i===c8)if(d0===c4)if(d1===c5)d=(!m||d2===255)&&A.tf(g,(a7-m0)*m1+a6-l9,m1,l,c8,c9,a6-c4,a7-c5,a8-a6,a9-a7,b6,b7,b8,b9,(255-c.dU(16)<<16|255-c.dU(8)<<8|255-c.dU(0))>>>0,d2)
if(d)return
A.rP(c.c,d2,n7,l.gt(),d0,d1,i,new A.cn([c4,c5,c6,c7]),l8.gt(),l9,m0,m1,new A.cn([a6,a7,a8,a9]),b6,b7,b8,b9,m,d3,n2)
return}d4=o2?l5.at:l4
if(d4==null)d5=l4
else{d6=d4.a.q(l6)
d=d4.b.q(l6)
if(0>=d.length)return A.a(d,0)
d=A.c3(d[0])
a=d6.length
if(0>=a)return A.a(d6,0)
a1=A.c3(d6[0])
if(1>=a)return A.a(d6,1)
a2=A.c3(d6[1])
if(2>=a)return A.a(d6,2)
d5=(d<<24|a1<<16|a2<<8|A.c3(d6[2]))>>>0}d7=o0&&d5!=null&&d5>>>24===255?l4:d5
if(e!==255||d7!=null){d=d7==null
d2=d?e:A.aF((d7>>>24)*e)
if(d2===0)return
b=n3.aK
if(!l5.aP(l6,b,n3.aL))return
a6=A.a3(A.bj(b,m6,m8,n0),m2,m4,-1)
a7=A.a3(A.bk(b,m7,m9,n1),m3,m5,-1)
a8=A.a2(A.bh(b,m6,m8,n0),m2,m4,1)
a9=A.a2(A.bi(b,m7,m9,n1),m3,m5,1)
c8=a8-a6
c9=a9-a7
if(c8<=0||c9<=0)return
a=c8*c9
l=n3.b3(n4*2,a)
if(n6)A.cv(l,a)
else A.cf(l.gt(),a)
A.d0(l5,l6,l7,l,a6,a7,c8,a6,a7,a8,a9,m6,m7,m8,m9,n0,n1,n2,n3,n4+1,n5,n6,0,!1,!1,o0,!1,!1)
d8=l.gt()
d9=l8.gt()
e0=(a7-m0)*m1+a6-l9
for(a=d9.length,a1=n7===0,a2=d8.length,e1=d9.$flags|0,e2=0;e2<c9;++e2,e0+=m1)for(e3=e2*c8,e4=0;e4<c8;++e4){e5=e3+e4
if(!(e5>=0&&e5<a2))return A.a(d8,e5)
e6=d8[e5]
if(e6===0)continue
if(d)e7=A.Q(e6,d2)
else{e8=(e6>>>24)*d2+128
e7=A.Q((d7&16777215|4278190080)>>>0,B.b.K(e8+B.b.K(e8,8),8))}e9=e0+e4
if(a1){if(!(e9>=0&&e9<a))return A.a(d9,e9)
e5=A.x(e7,d9[e9])}else{if(!(e9>=0&&e9<a))return A.a(d9,e9)
e5=A.bt(e7,d9[e9],n7)}e1&2&&A.d(d9)
if(!(e9>=0&&e9<a))return A.a(d9,e9)
d9[e9]=e5}return}if((l5.gaS()&8)!==0){f0=l5.db
f1=n3.fV(n4)
if(f0==null)A.bx(l5.a,l6,m6,m7,m8,m9,n0,n1,f1,0)
else A.qQ(l5,l6,m6,m7,m8,m9,n0,n1,n3,f1)
f2=f1[0]
f3=f1[1]
f4=f1[2]
f5=f1[3]
f6=f1[4]
f7=f1[5]}else{f7=n1
f6=n0
f5=m9
f4=m8
f3=m7
f2=m6}f8=n5&&(l5.gaS()&2)===0
f9=l5.z
d=f9!=null
if(d&&l5.ge6()){g0=f8&&l5.gkA()
g1=g0?n3.fO(l5,f2,f3,f4,f5,f6,f7,m2,m3,m4,m5):l4
if(g1==null){g2=A.br(n3.e1,n4)
A.ru(f9,l6,f2,f3,f4,f5,f6,f7,m2,m3,m4,m5,g2,n3)
if(g0)n3.dv(l5,f2,f3,f4,f5,f6,f7,m2,m3,m4,m5,g2)}else g2=g1
if(g2.b===0)return
if(n2!=null){g3=A.br(n3.e2,n4)
A.ii(g2,n2,g3)
if(g3.b===0)return
g4=g3}else g4=g2
g5=Math.max(m2,g4.c)
g6=Math.max(m3,g4.d)
g7=Math.min(m4,g4.e)
g8=Math.min(m5,g4.f)
if(g5>=g7||g6>=g8)return}else{g8=m5
g7=m4
g6=m3
g5=m2
g4=n2}g9=l5.b
h0=l5.f
a=g9==null
h1=!1
if(a)if(h0!=null){a1=!(Math.abs(f3)<1e-9&&Math.abs(f4)<1e-9)
h1=a1}h2=!h1&&g4!=null&&d&&l5.ge6()&&l5.j_(l6)
if(h2){c8=g7-g5
d=c8*(g8-g6)
h3=n3.b3(n4*2,d)
if(n6)A.cv(h3,d)
else A.cf(h3.gt(),d)
h4=l4
h5=c8
j=g6
k=g5
h6=0}else{h4=g4
h6=n7
h5=m1
j=m0
k=l9
h3=l8}if(!a)A.nZ(g9,l6,f,h3,k,j,h5,g5,g6,g7,g8,f2,f3,f4,f5,f6,f7,h4,n3,n4+1,f8,n6,h6)
if(h0!=null){h7=l5.hn(l6)
d=h0.c
d===$&&A.J()
a=h0.d
a===$&&A.J()
h8=h0.ge8()
a1=Math.abs(f3)<1e-9&&Math.abs(f4)<1e-9
h9=n3.aK
if(a1){if(h8)i0=h0.aP(h7,h9,n3.aL)
else{h9.$flags&2&&A.d(h9)
h9[0]=0
h9[1]=0
h9[2]=d
h9[3]=a
i0=!0}if(i0){i1=h8?1:0
d=-i1
i2=A.a3(A.bj(h9,f2,f4,f6),g5,g7,d)
i3=A.a2(A.bh(h9,f2,f4,f6),g5,g7,i1)
i4=A.a3(A.bk(h9,f3,f5,f7),g6,g8,d)
i5=A.a2(A.bi(h9,f3,f5,f7),g6,g8,i1)
if(i2<i3&&i4<i5)if(!h8)A.km(h0,h7,f,h3,k,j,h5,i2,i4,i3,i5,f2,f3,f4,f5,f6,f7,h4,n3,n4+1,f8,n6)
else{i6=i3-i2
i7=i5-i4
i8=h2?n4+1:n4
d=i6*i7
i9=n3.b3(i8*2,d)
if(n6)A.cv(i9,d)
else A.cf(i9.gt(),d)
A.km(h0,h7,255,i9,i2,i4,i6,i2,i4,i3,i5,f2,f3,f4,f5,f6,f7,l4,n3,i8+1,f8,n6)
if(h4!=null){j0=i9.gt()
d9=h3.gt()
j1=h4.b*2
j2=h4.a.gt()
for(d=d9.length,a=h6===0,a1=f!==255,a2=j0.length,e1=j2.length,e3=d9.$flags|0,j3=0;j3<j1;j3+=2){if(!(j3<e1))return A.a(j2,j3)
j4=j2[j3]
e5=j3+1
if(!(e5<e1))return A.a(j2,e5)
j5=j2[e5]
e2=j4>>>16
if(e2<i4||e2>=i5)continue
e4=j4&65535
j6=e4<i2?i2:e4
j7=e4+(j5>>>8)
if(j7>i3)j7=i3
if(j6>=j7)continue
j8=(j5&255)+1
j9=(e2-i4)*i6-i2
k0=(e2-j)*h5-k
for(e5=j8===256,k1=j6;k1<j7;++k1){k2=j9+k1
if(!(k2>=0&&k2<a2))return A.a(j0,k2)
e6=j0[k2]
if(e6===0)continue
k3=e5?e6:A.aj(e6,j8)
if(a1)k3=A.Q(k3,f)
if(k3===0)continue
e9=k0+k1
if(a){if(!(e9>=0&&e9<d))return A.a(d9,e9)
k2=A.x(k3,d9[e9])}else{if(!(e9>=0&&e9<d))return A.a(d9,e9)
k2=A.bt(k3,d9[e9],h6)}e3&2&&A.d(d9)
if(!(e9>=0&&e9<d))return A.a(d9,e9)
d9[e9]=k2}}}else if(!n6||!A.tb(h3,(i4-j)*h5+(i2-k),h5,i9,i6,i7,h6,f))A.nb(h3.gt(),i2-k,i4-j,h5,i9.gt(),0,0,i6,i6,i7,h6,f)}}}else if(h0.aP(h7,h9,n3.aL)){k4=A.a3(A.bj(h9,f2,f4,f6),g5,g7,-1)
k5=A.a3(A.bk(h9,f3,f5,f7),g6,g8,-1)
k6=A.a2(A.bh(h9,f2,f4,f6),g5,g7,1)
k7=A.a2(A.bi(h9,f3,f5,f7),g6,g8,1)
if(k4<k6&&k5<k7){i6=k6-k4
i8=h2?n4+1:n4
a1=i6*(k7-k5)
i9=n3.b3(i8*2,a1)
if(n6)A.cv(i9,a1)
else A.cf(i9.gt(),a1)
k8=h8?255:f
k9=h8?f:255
A.km(h0,h7,k8,i9,k4,k5,i6,k4,k5,k6,k7,f2,f3,f4,f5,f6,f7,l4,n3,i8+1,f8,n6)
a1=n3.gcn()
a1.n(0)
a1.ag(!0)
a1.A(f6,f7)
a2=f2*d
d=f3*d
a1.A(a2+f6,d+f7)
e1=f4*a
a=f5*a
a1.A(a2+e1+f6,d+a+f7)
a1.A(e1+f6,a+f7)
a1.ab()
n3.a.bF(n3.gcn(),!1,n3.gd5(),k4,k5,k6,k7)
l0=n3.gd5()
if(h4!=null){A.ii(n3.gd5(),h4,n3.gcm())
l0=n3.gcm()}j1=l0.b*2
j2=l0.a.gt()
j0=i9.gt()
d9=h3.gt()
for(d=j0.length,a=d9.length,a1=h6===0,a2=k9!==255,e1=j2.length,e3=d9.$flags|0,j3=0;j3<j1;j3+=2){if(!(j3<e1))return A.a(j2,j3)
j4=j2[j3]
e5=j3+1
if(!(e5<e1))return A.a(j2,e5)
j5=j2[e5]
e2=j4>>>16
e4=j4&65535
l1=j5>>>8
j8=(j5&255)+1
j9=(e2-k5)*i6+(e4-k4)
k0=(e2-j)*h5+(e4-k)
for(e5=j8===256,l2=0;l2<l1;++l2){k2=j9+l2
if(!(k2>=0&&k2<d))return A.a(j0,k2)
e6=j0[k2]
if(e6!==0){k3=e5?e6:A.aj(e6,j8)
if(a2)k3=A.Q(k3,k9)
if(k3===0)continue
e9=k0+l2
if(a1){if(!(e9>=0&&e9<a))return A.a(d9,e9)
k2=A.x(k3,d9[e9])}else{if(!(e9>=0&&e9<a))return A.a(d9,e9)
k2=A.bt(k3,d9[e9],h6)}e3&2&&A.d(d9)
if(!(e9>=0&&e9<a))return A.a(d9,e9)
d9[e9]=k2}}}}}}if(h2){j2=g4.a.gt()
j1=g4.b*2
l3=h3.gt()
d9=l8.gt()
for(d=d9.length,a=n7===0,a1=l3.length,a2=j2.length,e1=d9.$flags|0,j3=0;j3<j1;j3+=2){if(!(j3<a2))return A.a(j2,j3)
j4=j2[j3]
e3=j3+1
if(!(e3<a2))return A.a(j2,e3)
j5=j2[e3]
e2=j4>>>16
e4=j4&65535
l1=j5>>>8
j8=(j5&255)+1
j9=(e2-j)*h5+(e4-k)
k0=(e2-m0)*m1+(e4-l9)
for(e3=j8===256,l2=0;l2<l1;++l2){e5=j9+l2
if(!(e5>=0&&e5<a1))return A.a(l3,e5)
e6=l3[e5]
if(e6===0)continue
k3=e3?e6:A.aj(e6,j8)
e9=k0+l2
if(a){if(!(e9>=0&&e9<d))return A.a(d9,e9)
e5=A.x(k3,d9[e9])}else{if(!(e9>=0&&e9<d))return A.a(d9,e9)
e5=A.bt(k3,d9[e9],n7)}e1&2&&A.d(d9)
if(!(e9>=0&&e9<d))return A.a(d9,e9)
d9[e9]=e5}}}},
lW(a){var s
if(a<=0.000001)return 0.25
s=0.25/a
if(s<0.005)return 0.005
return s<1.5?s:1.5},
ru(a,b,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=b1.cG
if(c==null)c=b1.cG=A.cd(32,512)
s=A.lW(Math.max(Math.sqrt(a0*a0+a1*a1),Math.sqrt(a2*a2+a3*a3)))
r=b1.cH
if(r==null)r=b1.cH=A.cd(32,512)
q=new A.kl(r,c,b,s*s,a0,a1,a2,a3,a4,a5,b1,a6,a7,a8,a9,s)
if(a.length===1&&B.a.gak(a).gcA())q.$2(B.a.gak(a),b0)
else{p=b1.bC
o=A.br(p,0)
n=A.br(p,1)
m=A.br(p,2)
for(p=a.length,l=a8-a6,k=!1,j=0;j<a.length;a.length===p||(0,A.a9)(a),++j){i=a[j]
h=i.b
if(h==="n")continue
switch(h){case"s":h=3
break
case"i":h=4
break
case"f":h=5
break
default:h=2
break}q.$2(i,o)
g=i.c.q(b)
if(0>=g.length)return A.a(g,0)
f=B.b.L(B.d.V(A.nJ(g[0])*2.56),0,256)
if(f!==256)o.hW(f)
g=i.d
if(!g)e=!k&&h===3
else e=!0
if(e){if(m.b===0)for(d=a7;d<a9;++d)m.bV(d,a6,l,256)
if(g){o.bm(n)
A.es(m,n,o,3)}}g=!k
if(g&&h!==3)b0.bm(o)
else if(g)A.es(m,o,b0,h)
else{b0.bm(n)
A.es(n,o,b0,h)}k=!0}}},
qW(a,b,c,d,e){var s,r,q,p
for(s=a.r,r=a.e,q=r.$flags|0,p=0;p<s;++p){q&2&&A.d(r)
if(!(p<r.length))return A.a(r,p)
r[p]=1}A.oa(a,Math.abs(b),2,2,4,c,d,e)},
nZ(a,b,c,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=a.c,e=f.y
if((e&32)!==0)s=c
else{r=f.e.q(b)
if(0>=r.length)return A.a(r,0)
s=B.b.L(B.d.V(c*A.aV(r[0])/100),0,255)}if(s===0)return
if((e&8)===0){q=b4.fV(b5)
A.bx(f,b,a7,a8,a9,b0,b1,b2,q,0)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=q[4]
k=q[5]}else{k=b2
l=b1
m=b0
n=a9
o=a8
p=a7}j=b6&&(e&1)!==0
i=a.gcZ()
for(h=i.length-1,e=b5+1;h>=0;--h){if(!(h<i.length))return A.a(i,h)
g=i[h]
if(g instanceof A.M)A.nZ(g,b,s,d,a0,a1,a2,a3,a4,a5,a6,p,o,n,m,l,k,b3,b4,e,j,b7,b8)
else if(g instanceof A.al)A.o_(g,b,s,d,a0,a1,a2,a3,a4,a5,a6,p,o,n,m,l,k,b3,b4,j,b7,b8)}},
o_(f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9=null,f0=f1.c.q(f2)
if(0>=f0.length)return A.a(f0,0)
s=B.b.L(B.d.V(f3*A.aV(f0[0])/100),0,255)
if(s===0)return
f0=g8==null
r=f0&&f1.w==null&&h2===0
q=!1
if(f0){p=f1.w
if(p!=null){if(!p.ge7())if(h2===0)p=$.q!=null
else p=q
else p=q
q=p}}if(g9.r)o=(r||q)&&h1&&f4===g9.y&&f5===0&&f6===0&&f8>=0&&f9>=0&&g0<=g9.Q&&g1<=g9.as
else o=!1
n=!o&&h0&&f1.ge9()
f1.ge9()
if(n)m=g9.fO(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1)
else m=e9
if(m==null){p=f1.f
if((p&1)===0){if((p&64)===0)f1.dj()
p=(f1.f&256)!==0}else p=!1
if(p){if(g9.r&&f4===g9.y)g9.aR()
l=g9.aK
if(!f1.b1(f2,l,g9.aL))return
k=A.a3(A.bj(l,g2,g4,g6),f8,g0,-2)
j=A.a3(A.bk(l,g3,g5,g7),f9,g1,-2)
i=A.a2(A.bh(l,g2,g4,g6),f8,g0,2)
h=A.a2(A.bi(l,g3,g5,g7),f9,g1,2)
if(k>=i||j>=h)return
m=g9.gbw()
if(f1.gal()===1)A.dF(f1.bl(0),f2,g2,g3,g4,g5,g6,g7,k,j,i,h,(f1.f&2)!==0,m,g9,0)
else{p=f1.a
p=t.j.b(p)?t.u.a(p):A.i([t.n.a(p)],t.o)
A.lY(p,0,f1.gal(),f2,g2,g3,g4,g5,g6,g7,k,j,i,h,(f1.f&2)!==0,m,g9,0)}}else{g=o&&!n
if(g9.r&&!g&&f4===g9.y)g9.aR()
if(r&&h1&&!n){f=f1.gez()
if(f!=null){l=g9.aK
if(!f1.b1(f2,l,g9.aL))return
e=A.a3(A.bj(l,g2,g4,g6),f8,g0,-2)
d=A.a3(A.bk(l,g3,g5,g7),f9,g1,-2)
c=A.a2(A.bh(l,g2,g4,g6),f8,g0,2)
b=A.a2(A.bi(l,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
a=g9.dE(f,f2)
if(a.r===0)return
a0=A.dG(f1,f2,s)
p=f1.f&2
if(g?g9.h_(a,g2,g3,g4,g5,g6,g7,p!==0,e,d,c,b,a0):g9.a.kU(a,g2,g3,g4,g5,g6,g7,p!==0,e,d,c,b,f4,f5,f6,f7,a0))return
if(g)g9.aR()}}a1=f1.gkj()
p=!1
if(a1!=null)if(r)if(h1)p=!n
if(p){p=a1.c
a2=p.q(f2)
a3=a2.length/6|0
if(a3>=1&&a3<=128&&f1.b1(f2,g9.aK,g9.aL)){l=g9.aK
e=A.a3(A.bj(l,g2,g4,g6),f8,g0,-2)
d=A.a3(A.bk(l,g3,g5,g7),f9,g1,-2)
c=A.a2(A.bh(l,g2,g4,g6),f8,g0,2)
b=A.a2(A.bi(l,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
a4=a1.d
a5=a1.e
a6=a5.length
if(a6!==0){a7=p.b
a8=a7.a.a
a9=a7.e
if(!(a9>=0&&a9<a8.length))return A.a(a8,a9)
if(f2<=a8[a9])a4=B.a.gZ(a5).a
else if(f2>=a7.gcV())a4=B.a.ga3(a5).a
else{p=p.f
if(!(p<a6))return A.a(a5,p)
b0=a5[p]
b1=b0.b
a4=b0.a&&b1}}a0=A.dG(f1,f2,s)
p=f1.f&2
if(g?g9.jJ(a2,a3,a4,g2,g3,g4,g5,g6,g7,0.0625,p!==0,e,d,c,b,a0):g9.a.dR(a2,a3,a4,g2,g3,g4,g5,g6,g7,0.0625,p!==0,e,d,c,b,f4,f5,f6,f7,a0))return
if(g)g9.aR()}}if((f1.f&1)!==0&&r&&h1&&!n&&g9.a.d){p=f1.d.q(f2)
if(0>=p.length)return A.a(p,0)
b2=p[0]
if(b2<=0)return
b3=g9.aK
if(!f1.b1(f2,b3,g9.aL))return
e=A.a3(A.bj(b3,g2,g4,g6),f8,g0,-2)
d=A.a3(A.bk(b3,g3,g5,g7),f9,g1,-2)
c=A.a2(A.bh(b3,g2,g4,g6),f8,g0,2)
b=A.a2(A.bi(b3,g3,g5,g7),f9,g1,2)
if(e>=c||d>=b)return
b4=A.lW(Math.max(Math.sqrt(g2*g2+g3*g3),Math.sqrt(g4*g4+g5*g5)))
b5=f1.gk0()
if(g&&b5!=null){p=b5.c
a2=p.q(f2)
a3=a2.length/6|0
b6=b5.d
a5=b5.e
a6=a5.length
if(a6!==0){a7=p.b
a8=a7.a.a
a9=a7.e
if(!(a9>=0&&a9<a8.length))return A.a(a8,a9)
if(f2<=a8[a9]){a4=B.a.gZ(a5).a
b6=a4}else if(f2>=a7.gcV()){a4=B.a.ga3(a5).a
b6=a4}else{p=p.f
if(!(p<a6))return A.a(a5,p)
b7=a5[p]
b8=b7.a
b1=b7.b
a4=b8&&b1
b6=b8}}else a4=b6
if(b6===a4&&a3>=1&&a3<=128){a0=A.dG(f1,f2,s)
p=f1.f
if(g9.jK(a2,a3,a4,b2*0.5,p>>>2&3,p>>>4&3,f1.r,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,a0))return}}if(g)p=f1.ge9()
else p=!1
b9=p?g9.jG(f1,b4):e9
p=b9==null
c0=p?e9:b9.c
c1=g9.gcn()
if(c0==null){c2=b4*b4
c1.n(0)
for(c3=f1.gal()-1,a5=t.n,a6=t.j,a8=t.u;c3>=0;--c3){a9=f1.a
A.bv(a6.b(a9)?J.O(a8.a(a9),c3):a5.a(a9),f2,1,0,0,1,0,0,c2,c1,g9,0,0)}if(c1.r===0)return
c4=f1.x
if(c4!=null){c5=g9.gh6()
c5.n(0)
A.nG(c1,c4,f2,c5,g9.gcd())
if(c5.r===0)return
c1=c5}if(!p)c0=g9.iN(b9,f1,c1,b2*0.5)}a0=A.dG(f1,f2,s)
if(c0!=null)c6=g9.h_(c0,g2,g3,g4,g5,g6,g7,!1,e,d,c,b,a0)
else{p=f1.f
a5=f1.r
a6=b2*0.5
a8=p>>>2
p=p>>>4
c6=g?g9.jN(c1,a6,a8&3,p&3,a5,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,a0):g9.a.i3(c1,a6,a8&3,p&3,a5,b4,g2,g3,g4,g5,g6,g7,e,d,c,b,f4,f5,f6,f7,a0,g9.gct())}if(c6)return
if(g)g9.aR()}if(!A.rt(f1,f2,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g9))return
e=g9.cM
d=g9.cN
c=g9.cO
b=g9.cP
p=f1.f
c7=(p&1)===0&&(p&2)!==0
if(q&&g){p=f1.w
p.toString
c8=g2*g5-g3*g4
if(Math.abs(c8)<=1e-12)return
c9=1/c8
d0=A.nM(p,f2,g9)
d1=p.d.q(f2)
d2=p.e.q(f2)
a5=g9.gaU()
a6=d1.length
if(0>=a6)return A.a(d1,0)
a8=d1[0]
if(1>=a6)return A.a(d1,1)
a6=d1[1]
a9=d2.length
if(0>=a9)return A.a(d2,0)
d3=d2[0]
if(1>=a9)return A.a(d2,1)
g9.jL(a5,c7,e,d,c,b,d0,p.c.a!=null,s,p.w,g5*c9,-g3*c9,-g4*c9,g2*c9,(g4*g7-g5*g6)*c9,(g3*g6-g2*g7)*c9,a8,a6,d3,d2[1])
g9.aR()}if(r&&h1){a0=A.dG(f1,f2,s)
if(g)d4=g9.jM(g9.gaU(),c7,e,d,c,b,a0)
else{p=g9.gaU()
a5=n?g9.gbw():e9
d4=g9.a.kT(p,c7,a5,e,d,c,b,f4,f5,f6,f7,a0)}if(d4){if(n&&g9.gbw().b>0)g9.dv(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1,g9.gbw())
return}if(g)g9.aR()}else if(r&&!h1&&!n){a0=A.dG(f1,f2,s)
p=g9.a
a5=g9.gaU()
a6=f4.gt()
a8=p.ay
if((a8==null?p.ay=A.mH(p.a):a8).kS(a5,c7,e,d,c,b,a6,f5,f6,f7,a0))return}g9.a.bF(g9.gaU(),c7,g9.gbw(),e,d,c,b)
m=g9.gbw()}if(n&&m.b>0)g9.dv(f1,g2,g3,g4,g5,g6,g7,f8,f9,g0,g1,m)}if(!f0){A.ii(m,g8,g9.gcm())
m=g9.gcm()}if(m.b===0)return
if(g9.r&&f4===g9.y)g9.aR()
d5=h1?f4:e9
d6=f1.w
if(d6==null){a0=A.dG(f1,f2,s)
if(h2===0)A.nc(f4.gt(),f5,f6,f7,m,a0,d5,e9,e9)
else A.pY(f4.gt(),f5,f6,f7,m,a0,h2,d5)}else{c8=g2*g5-g3*g4
if(Math.abs(c8)<=1e-12)return
c9=1/c8
d7=g5*c9
d8=-g3*c9
d9=-g4*c9
e0=g2*c9
e1=(g4*g7-g5*g6)*c9
e2=(g3*g6-g2*g7)*c9
d0=A.nM(d6,f2,g9)
d1=d6.d.q(f2)
d2=d6.e.q(f2)
if(d6.ge7()){f0=d2.length
if(0>=f0)return A.a(d2,0)
p=d2[0]
a5=d1.length
if(0>=a5)return A.a(d1,0)
e3=p-d1[0]
if(1>=f0)return A.a(d2,1)
f0=d2[1]
if(1>=a5)return A.a(d1,1)
e4=f0-d1[1]
e5=d6.kx(f2,e3,e4)
e6=e5!=null
if(e6){e7=Math.max(0.001,Math.sqrt(e3*e3+e4*e4))
A.rY(f4.gt(),f5,f6,f7,m,d0.gt(),s,h2,new A.f1([d7,d8,d9,e0,e1,e2]),d1[0],d1[1],e7,e5)}e8=e6}else e8=!1
f0=!1
if(!e8)if(d5!=null){p=$.q
if(p!=null){f0=m.a
p=m.b
a5=d6.w
a6=d1.length
if(0>=a6)return A.a(d1,0)
a8=d1[0]
if(1>=a6)return A.a(d1,1)
a6=d1[1]
a9=d2.length
if(0>=a9)return A.a(d2,0)
d3=d2[0]
if(1>=a9)return A.a(d2,1)
d3=A.te(d5,f5,f6,f7,f0,p,d0,s,h2,a5,d7,d8,d9,e0,e1,e2,a8,a6,d3,d2[1])
f0=d3}}if(!(f0?!0:e8)){f0=d1.length
p=d2.length
if(d6.w){a5=f4.gt()
a6=d0.gt()
if(0>=f0)return A.a(d1,0)
a8=d1[0]
if(1>=f0)return A.a(d1,1)
f0=d1[1]
if(0>=p)return A.a(d2,0)
a9=d2[0]
if(1>=p)return A.a(d2,1)
A.q_(a5,f5,f6,f7,m,a6,s,d7,d8,d9,e0,e1,e2,a8,f0,a9,d2[1])}else{a5=f4.gt()
a6=d0.gt()
if(0>=f0)return A.a(d1,0)
a8=d1[0]
if(1>=f0)return A.a(d1,1)
f0=d1[1]
if(0>=p)return A.a(d2,0)
a9=d2[0]
if(1>=p)return A.a(d2,1)
A.pZ(a5,f5,f6,f7,m,a6,s,d7,d8,d9,e0,e1,e2,a8,f0,a9,d2[1])}}}},
d_(a){var s,r,q
t.n.a(a)
A:{if(a instanceof A.aZ){s=a.c
if(s===$){r=a.b!==1||B.a.b_(a.a,A.th())
a.c!==$&&A.b0()
a.c=r
s=r}q=s
break A}if(a instanceof A.M){if((a.d&1)===0)a.bt()
q=(a.d&4)!==0
break A}if(a instanceof A.L){q=A.d_(a.a)
break A}q=!1
break A}return q},
lY(a,b,c,d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j
if(c-b===1&&A.d_(J.O(a,b))){A.dF(J.O(a,b),d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,a6,a7,a8)
return}s=a7.gaU()
s.n(0)
for(r=J.A(a),q=b;q<c;++q){p=r.h(a,q)
if(!A.d_(p))A.bv(p,d,e,f,g,h,i,a0,0.0625,s,a7,0,0)}if(s.r===0)a6.n(0)
else a7.a.bF(s,a5,a6,a1,a2,a3,a4)
o=a8*2
for(n=a8+1,m=a7.bC,l=o+1,q=b,k=null,j=null;q<c;++q){p=r.h(a,q)
if(!A.d_(p))continue
if(a6.b===0)A.dF(p,d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,a6,a7,n)
else{if(k==null)k=A.br(m,o)
A.dF(p,d,e,f,g,h,i,a0,a1,a2,a3,a4,a5,k,a7,n)
if(j==null)j=A.br(m,l)
j.bm(a6)
A.es(j,k,a6,a5?5:2)}}},
dF(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
A:{s=a1 instanceof A.M
r=s?a1:null
if(s){s=r.c
if((s.y&8)===0){q=b5.f9(b6)
A.bx(s,a2,a3,a4,a5,a6,a7,a8,q,0)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=q[4]
k=q[5]}else{k=a8
l=a7
m=a6
n=a5
o=a4
p=a3}s=b6+1
if(r.gal()===1)A.dF(r.bl(0),a2,p,o,n,m,l,k,a9,b0,b1,b2,b3,b4,b5,s)
else A.lY(r.gi0(),0,r.gal(),a2,p,o,n,m,l,k,a9,b0,b1,b2,b3,b4,b5,s)
break A}s=a1 instanceof A.L
j=s?a1:null
if(s){A.dF(j.a,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6+1)
break A}s=a1 instanceof A.aZ
i=s?a1:null
if(s){h=i.a
s=i.b
if(s===1){A.lY(h,0,h.length,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6+1)
return}g=h.length
if(g===0){b4.n(0)
return}f=new A.kk(a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b5,b6)
if(0>=g)return A.a(h,0)
f.$2(h[0],b4)
if(h.length===1){if(s===3||s===4)b4.n(0)
return}e=b6*2
g=b5.bC
d=A.br(g,e)
c=A.br(g,e+1)
for(g=s!==3,b=s===4,a=1;a<h.length;++a){if(b4.b===0)a0=!g||b
else a0=!1
if(a0)return
f.$2(h[a],c)
d.bm(b4)
A.es(d,c,b4,s)}break A}throw A.b(A.as("Expected a boolean path"))}},
rt(a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
if((a4.f&1)!==0){s=a4.d.q(a5)
if(0>=s.length)return A.a(s,0)
r=s[0]
if(r<=0)return!1}else r=0
q=b6.aK
if(!a4.b1(a5,q,b6.aL))return!1
p=A.a3(A.bj(q,b0,b2,b4),a6,a8,-2)
o=A.a3(A.bk(q,b1,b3,b5),a7,a9,-2)
n=A.a2(A.bh(q,b0,b2,b4),a6,a8,2)
m=A.a2(A.bi(q,b1,b3,b5),a7,a9,2)
if(p>=n||o>=m)return!1
l=a4.gez()
if(l!=null){k=b6.dE(l,a5)
if(k.r===0)return!1
s=b6.gaU()
s.n(0)
s.aF(k,b0,b1,b2,b3,b4,b5)
b6.cM=p
b6.cN=o
b6.cO=n
b6.cP=m
return!0}if((a4.f&1)===0&&a4.x==null&&a4.gal()===1){j=a4.bl(0)
while(j instanceof A.L)j=j.a
if(j instanceof A.ao&&!j.gN()){i=b6.gaU()
i.n(0)
A.nO(j,a5,0.0625,i,!0,b0,b1,b2,b3,b4,b5);++b6.a.w
if(i.r===0)return!1
b6.cM=p
b6.cN=o
b6.cO=n
b6.cP=m
return!0}}h=A.lW(Math.max(Math.sqrt(b0*b0+b1*b1),Math.sqrt(b2*b2+b3*b3)))
g=h*h
f=b6.gcn()
f.n(0)
for(e=a4.gal()-1,s=t.n,d=t.j,c=t.u;e>=0;--e){b=a4.a
A.bv(d.b(b)?J.O(c.a(b),e):s.a(b),a5,1,0,0,1,0,0,g,f,b6,0,0)}if(f.r===0)return!1
a=a4.x
if(a!=null){a0=b6.gh6()
a0.n(0)
A.nG(f,a,a5,a0,b6.gcd())
if(a0.r===0)return!1
a1=a0}else a1=f
if((a4.f&1)!==0){a2=b6.gct()
a2.n(0)
s=a4.f
A.oa(a1,r*0.5,s>>>2&3,s>>>4&3,a4.r,h,a2,b6.gdF())
if(a2.r===0)return!1
a1=a2}a3=b6.gaU()
a3.n(0)
a3.aF(a1,b0,b1,b2,b3,b4,b5)
b6.cM=p
b6.cN=o
b6.cO=n
b6.cP=m
return!0},
dG(a,b,c){var s,r,q=a.b.q(b),p=q.length
if(0>=p)return A.a(q,0)
s=A.c3(q[0])
if(1>=p)return A.a(q,1)
r=A.c3(q[1])
if(2>=p)return A.a(q,2)
return A.nd(c,s,r,A.c3(q[2]))},
nM(a,b,c){var s,r,q,p,o,n,m,l=a.c
if(l.a!=null){s=c.e4
r=s.h(0,a)
if(r!=null)return r.b
if(s.a>=256){if(c.r)c.aR()
c.bu()
s.H(0,new A.ag(s,s.$ti.i("ag<1>")).gZ(0)).b.a2()}q=A.hZ(1024)
p=c.k1
p.toString
s.j(0,a,new A.at(p,q,t.oU))
A.nN(a,l.q(b),q.gt())
return q}o=l.q(b)
l=a.a
n=c.iT(l,o)
if(n!=null)return n
if(c.c0>=128)c.fI()
q=A.hZ(1024)
m=A.mX(l,o)
s=c.cL
p=s.h(0,m)
if(p==null){p=A.i([],t.dq)
s.j(0,m,p)
s=p}else s=p
p=c.k1
p.toString
J.ms(s,new A.cQ(p,l,new Float32Array(A.by(o)),q));++c.c0
A.nN(a,o,q.gt())
return q},
nN(c9,d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=c9.a,c7=c9.x,c8=c9.y
for(s=d0.length,r=c8.length,q=0;q<c6;++q){p=4*q
o=3*q
n=p+1
if(!(n<s))return A.a(d0,n)
n=A.lJ(d0[n])
c7.$flags&2&&A.d(c7)
m=c7.length
if(!(o<m))return A.a(c7,o)
c7[o]=n
n=o+1
l=p+2
if(!(l<s))return A.a(d0,l)
l=A.lJ(d0[l])
c7.$flags&2&&A.d(c7)
if(!(n<m))return A.a(c7,n)
c7[n]=l
l=o+2
n=p+3
if(!(n<s))return A.a(d0,n)
n=A.lJ(d0[n])
c7.$flags&2&&A.d(c7)
if(!(l<m))return A.a(c7,l)
c7[l]=n
if(!(p<s))return A.a(d0,p)
k=d0[p]
if(k<=0)j=0
else j=k>=1?1:k
if(q>0){n=q-1
if(!(n<r))return A.a(c8,n)
n=j<c8[n]}else n=!1
if(n){n=q-1
if(!(n>=0&&n<r))return A.a(c8,n)
n=c8[n]}else n=j
c8.$flags&2&&A.d(c8)
if(!(q<r))return A.a(c8,q)
c8[q]=n}if(c9.b===0){for(s=d1.$flags|0,i=c6-1,n=c7.length,h=0,g=-1,f=-1,e=0,d=0,c=0,b=0,a=0,a0=0,a1=0,a2=0,a3=0;a3<1024;++a3){a4=a3*0.0009775171065493646
for(;;){if(h<i){m=h+1
if(!(m>=0&&m<r))return A.a(c8,m)
m=c8[m]<=a4}else m=!1
if(!m)break;++h}if(h===0)a5=0
else{if(!(h>=0&&h<r))return A.a(c8,h)
a5=a4<c8[h]?h-1:h}a6=a5+1
a6=a6<c6?a6:i
if(a5!==g||a6!==f){if(!(a5>=0&&a5<r))return A.a(c8,a5)
e=c8[a5]
if(!(a6>=0&&a6<r))return A.a(c8,a6)
a7=c8[a6]-e
d=a7<=1e-12?0:1/a7
a8=a5*3
a9=a6*3
if(!(a8>=0&&a8<n))return A.a(c7,a8)
c=c7[a8]
m=a8+1
if(!(m<n))return A.a(c7,m)
b=c7[m]
m=a8+2
if(!(m<n))return A.a(c7,m)
a=c7[m]
if(!(a9>=0&&a9<n))return A.a(c7,a9)
a0=c7[a9]-c
m=a9+1
if(!(m<n))return A.a(c7,m)
a1=c7[m]-b
m=a9+2
if(!(m<n))return A.a(c7,m)
a2=c7[m]-a
f=a6
g=a5}b0=d===0?0:(a4-e)*d
if(b0<=0)b1=0
else b1=b0>=1?1:b0
b2=c+a0*b1
b3=b+a1*b1
b4=a+a2*b1
if(b2<=0)b5=0
else b5=b2>=1?255:B.d.I(b2*255+0.5)
if(b3<=0)b6=0
else b6=b3>=1?255:B.d.I(b3*255+0.5)
if(b4<=0)b7=0
else b7=b4>=1?255:B.d.I(b4*255+0.5)
s&2&&A.d(d1)
if(!(a3<d1.length))return A.a(d1,a3)
d1[a3]=(b5<<16|b6<<8|b7|4278190080)>>>0}return}b8=c6*4
b9=b8+2
for(i=c6-1,n=c7.length,m=s-1,l=b8+1,h=0,g=-1,f=-1,e=0,d=0,c=0,b=0,a=0,a0=0,a1=0,a2=0,a3=0;a3<1024;++a3){a4=a3*0.0009775171065493646
for(;;){if(h<i){c0=h+1
if(!(c0>=0&&c0<r))return A.a(c8,c0)
c0=c8[c0]<=a4}else c0=!1
if(!c0)break;++h}if(h===0)a5=0
else{if(!(h>=0&&h<r))return A.a(c8,h)
a5=a4<c8[h]?h-1:h}a6=a5+1
a6=a6<c6?a6:i
if(a5!==g||a6!==f){if(!(a5>=0&&a5<r))return A.a(c8,a5)
e=c8[a5]
if(!(a6>=0&&a6<r))return A.a(c8,a6)
a7=c8[a6]-e
d=a7<=1e-12?0:1/a7
a8=a5*3
a9=a6*3
if(!(a8>=0&&a8<n))return A.a(c7,a8)
c=c7[a8]
c0=a8+1
if(!(c0<n))return A.a(c7,c0)
b=c7[c0]
c0=a8+2
if(!(c0<n))return A.a(c7,c0)
a=c7[c0]
if(!(a9>=0&&a9<n))return A.a(c7,a9)
a0=c7[a9]-c
c0=a9+1
if(!(c0<n))return A.a(c7,c0)
a1=c7[c0]-b
c0=a9+2
if(!(c0<n))return A.a(c7,c0)
a2=c7[c0]-a
f=a6
g=a5}b0=d===0?0:(a4-e)*d
if(b0<=0)b1=0
else b1=b0>=1?1:b0
b2=c+a0*b1
b3=b+a1*b1
b4=a+a2*b1
if(!(b8>=0&&b8<s))return A.a(d0,b8)
if(a4<=d0[b8]){if(!(l>=0&&l<s))return A.a(d0,l)
c1=d0[l]}else{for(;;){if(b9<s){if(!(b9>=0))return A.a(d0,b9)
c0=d0[b9]<a4}else c0=!1
if(!c0)break
b9+=2}if(b9>=s){if(!(m>=0))return A.a(d0,m)
c1=d0[m]}else{if(!(b9>=0))return A.a(d0,b9)
c0=d0[b9]
c2=b9-2
if(!(c2>=0))return A.a(d0,c2)
c2=d0[c2]
c3=c0-c2
c4=c3===0?0:(a4-c2)/c3
c0=b9-1
if(!(c0>=0))return A.a(d0,c0)
c0=d0[c0]
c2=b9+1
if(!(c2<s))return A.a(d0,c2)
c1=c0+(d0[c2]-c0)*c4}}if(c1<=0)c5=0
else c5=c1>=1?255:B.d.I(c1*255+0.5)
if(b2<=0)b5=0
else b5=b2>=1?255:B.d.I(b2*255+0.5)
if(b3<=0)b6=0
else b6=b3>=1?255:B.d.I(b3*255+0.5)
if(b4<=0)b7=0
else b7=b4>=1?255:B.d.I(b4*255+0.5)
c0=A.nd(c5,b5,b6,b7)
d1.$flags&2&&A.d(d1)
if(!(a3<d1.length))return A.a(d1,a3)
d1[a3]=c0}},
nK(a,b){var s,r,q,p,o,n,m=a==null?null:a.a
if(m==null)m=B.u
s=b.b
r=s.length
if(r===0)return m
q=A.fC(m,t.N,t.A)
for(p=0;p<r;++p){o=s[p]
n=o.a
if(n.a===B.A&&o.b===B.p)q.j(0,B.a.gak(n.b),A.o0(o))}return q},
nU(a){var s,r,q,p=a.h(0,"ty"),o=a.h(0,"mn")
A:{s=21===p
if(s){r="ADBE Fill"===o
q=o}else{q=null
r=!1}if(r){r=B.ad
break A}if(28===p){if(s)r=q
else{r=o
q=r
s=!0}r="ADBE Set Matte3"===r}else r=!1
if(r){r=B.bZ
break A}if(5===p)r="ADBE Layer Control"===(s?q:o)
else r=!1
if(r){r=B.ae
break A}r=null
break A}return r},
nl(a){var s,r,q=A.i([],t.fa),p=t.mr,o=A.i([],p),n=A.i([],t.aQ)
p=A.i([],p)
s=$.mh()
r=$.lc()
return new A.jC(new A.cE(s,r,$.mi(),r,a),q,o,n,p)},
jT(){return new A.he(A.B(t.S,t.K),new Float32Array(1))},
eJ(a,b){return new A.bU(b,a,A.i([],t.k))},
nj(a){var s,r={}
r.a=null
s=A.bu()
s.se5(new A.iY(r,s,new A.iZ(s)))
s.a0().$1(a)},
ni(a){var s,r,q,p,o,n
for(s=a.length,r=0;r<s;++r){q=a.charCodeAt(r)
p=q>=48&&q<=57
o=q>=65&&q<=70
n=q>=97&&q<=102
if(!p&&!o&&!n)return!1}return!0},
qd(b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8={},a9=b2.x,b0=a9.length,b1=Math.max(8,b0)
a8.a=new Int32Array(b1)
a8.b=new Uint32Array(b1)
a8.c=0
a8.d=new Float64Array(0)
a8.e=0
s=A.i([],t.jf)
r=new Float64Array(2)
r.$flags&2&&A.d(r)
r[0]=1
r[1]=0
a8.f=r
a8.r=2
b1=new A.jd(a8,s)
q=new Float64Array(6)
a8.w=0
a8.x=new Int32Array(0)
a8.y=new Float64Array(b0)
a8.z=new Float64Array(b0)
a8.Q=0
p=t.gP
o=A.i([],p)
n=A.i([],t.d)
a8.as=new Float64Array(0)
a8.at=0
m=A.i([],p)
l=A.i([],t.ml)
p=t.k
k=A.i([],p)
j=A.i([],t.dz)
i=t.X
h=A.i([],i)
g=A.i([],p)
f=A.i([],i)
new A.je(a8,new A.jc(a8,b1),new A.jk(),q,new A.ja(b1),n,new A.jj(a8),l,new A.jl(a8),o,g,f,new A.jb(a8),m,k,j,h).$8(b2,-1,!0,0,1,0,0,a9.length>=24)
e=A.qb(b2,g,f)
a9=a8.c
b1=a8.a
b1=a9===b1.length?b1:B.f.aC(b1,0,a9)
p=a8.c
i=a8.b
d=i.length
p=p===d?i:new Uint32Array(i.subarray(0,A.hn(0,p,d)))
i=a8.e
d=a8.d
i=i===d.length?d:B.h.aC(d,0,i)
d=A.ah(s,t.iw)
d.$flags=1
c=a8.r
b=a8.f
c=c===b.length?b:B.h.aC(b,0,c)
b=a8.w
a=a8.x
a0=b*4
a=a.length===a0?a:B.f.aC(a,0,a0)
a0=a8.Q
a1=a8.y
a0=a0===a1.length?a1:B.h.aC(a1,0,a0)
a1=a8.Q
a2=a8.z
a1=a1===a2.length?a2:B.h.aC(a2,0,a1)
a2=t.mc
a3=A.ah(o,a2)
a3.$flags=1
a4=A.ah(n,t.A)
a4.$flags=1
a5=a8.at
a8=a8.as
a8=a5===a8.length?a8:B.h.aC(a8,0,a5)
a2=A.ah(m,a2)
a2.$flags=1
a5=A.ah(l,t.r)
a5.$flags=1
a6=A.ah(k,t.C)
a6.$flags=1
a7=A.ah(j,t.c)
a7.$flags=1
return new A.j6(a9,b1,p,i,d,c,b,a,a0,a1,a3,a4,a8,a2,a5,a6,a7,new Int32Array(A.by(h)),k.length!==0,e.a,e.b,e.c)},
qb(a,b,c){var s,r,q,p,o,n,m,l,k=a.e
k===$&&A.J()
s=a.f
s===$&&A.J()
if(b.length>=24&&s>k){r=A.po([k,s],t.i)
for(q=b.length,p=0;p<b.length;b.length===q||(0,A.a9)(b),++p){o=b[p]
n=o.c
if(n>k&&n<s)r.k(0,n)
n=o.d
if(n>k&&n<s)r.k(0,n)
if(r.a>513)break}k=r.a
if(k>=3&&k<=513){k=A.ah(r,r.$ti.c)
m=new Float64Array(A.by(k))
B.h.d_(m)
l=A.qc(m,b,c)
return new A.aL(m,l.a,l.b)}}k=new Float64Array(0)
s=new Int32Array(0)
return new A.aL(k,s,new Int32Array(0))},
qc(a,b,c){var s,r,q,p,o,n,m,l,k,j=a.length-1,i=j+1,h=new Int32Array(i),g=new Uint16Array(i),f=new A.j8(h,g,b,new A.j7(a,j),c)
f.$1(null)
s=new Int32Array(i)
r=Math.max(16,B.b.a4(b.length*4,j))
for(q=0,p=0;p<j;p=o){q+=h[p]
o=p+1
n=s[p]
m=q>r
l=m?2:q
if(!(o<i))return A.a(s,o)
s[o]=n+l
n=m?-1:s[p]
if(!(p<i))return A.a(h,p)
h[p]=n}n=B.f.ga3(s)
k=new Int32Array(n)
if(!(j>=0&&j<i))return A.a(g,j)
g[j]=j
for(p=j-1;p>=0;--p)if(h[p]<0){m=s[p]+1
l=B.a.ga3(c)
if(!(m>=0&&m<n))return A.a(k,m)
k[m]=l
g[p]=g[p+1]}else{if(!(p<i))return A.a(g,p)
g[p]=p}f.$1(k)
return new A.C(s,k)},
rm(a,b){var s,r,q,p,o,n,m,l
for(s=a.x,r=s.length,q=b.x,p=0;p<r;++p){o=s[p]
n=o.cx
m=q.length
if(!(n<m))return A.a(q,n)
l=q[n]
n=o.db
if(n!=null){n=n.cx
if(!(n<m))return A.a(q,n)
l.db=q[n]}n=o.ay
if(n!=null){n=n.cx
if(!(n<m))return A.a(q,n)
l.ay=q[n]}}},
nV(a,b,c){var s,r,q,p,o,n,m=b+c*4
for(s=a.length,r=a.$flags|0,q=b;q<m;q+=4){p=q+1
if(!(p>=0&&p<s))return A.a(a,p)
o=a[p]
n=$.ld()
o=B.d.V(B.d.L(o,0,1)*255)
if(!(o>=0&&o<256))return A.a(n,o)
o=n[o]
r&2&&A.d(a)
a[p]=o
o=q+2
if(!(o>=0&&o<s))return A.a(a,o)
p=B.d.V(B.d.L(a[o],0,1)*255)
if(!(p>=0&&p<256))return A.a(n,p)
a[o]=n[p]
p=q+3
if(!(p>=0&&p<s))return A.a(a,p)
o=B.d.V(B.d.L(a[p],0,1)*255)
if(!(o>=0&&o<256))return A.a(n,o)
a[p]=n[o]}},
lN(a,b,c,d,e,f,g){var s=a*4,r=Math.max(0,B.b.P(b.gbJ()-s,2)),q=new Float32Array(a*3),p=new Float64Array(a),o=Math.max(0,B.b.P(b.gbJ()-s,2))
new Float64Array(o)
o=Math.max(2,a+Math.max(0,B.b.P(b.gbJ()-s,2)))
new Float64Array(o)
s=Math.max(2,a+Math.max(0,B.b.P(b.gbJ()-s,2)))
new Uint32Array(s)
return new A.cj(a,r,b,c,d,f,g,e,q,p)},
nv(a,b,c,d,e){return new A.c_(a,b,c,d,e,A.B(t.S,t.p3))},
lL(a,b){var s=a.length
return new A.eK(a,b,new Float64Array(s))},
qq(a,b){var s,r,q,p,o,n,m,l,k
for(s=J.A(b),r=a.length,q=0,p=0,o=-1,n=0;p<s.gl(b);){m=q<r
if(m){if(!(q>=0))return A.a(a,q)
l=a[q]==="**"}else l=!1
if(l){k=q+1
n=p
o=q
q=k}else{if(m){if(!(q>=0))return A.a(a,q)
m=a[q]
m=m==="*"||m===s.h(b,p)}else m=!1
if(m){++q;++p}else{if(o>=0){q=o+1;++n}else return!1
p=n}}}for(;;){if(q<r){if(!(q>=0))return A.a(a,q)
s=a[q]==="**"}else s=!1
if(!s)break;++q}return q===r},
o0(a){var s,r,q,p,o,n,m,l,k,j,i=null,h=a.b,g=h===B.p,f=h===B.C||h===B.y,e=new A.kn(g,a,f,h===B.t||h===B.y?100:1)
h=a.e
s=h.length
if(s<2){h=new Float32Array(A.by(e.$1(0)))
return new A.F(h,i,g?2:0)}r=e.$1(0)
q=J.A(r)
p=s*q.gl(r)
o=new Float32Array(p)
n=new Int32Array(s)
for(m=a.f,l=m.length,k=0;k<s;++k){B.e.hX(o,k*q.gl(r),e.$1(k))
if(!(k<l))return A.a(m,k)
j=m[k]?1:0
if(!(k<s))return A.a(n,k)
n[k]=j|8}h=new Float64Array(A.by(h))
s=q.gl(r)
q=q.gl(r)
m=$.hv()
l=$.lc()
h=A.hO(new A.cE(h,o,n,l,m),!0,h.length,i,0,!1,q,-1,0,p,0,i,s)
return new A.F(i,h,(g?2:0)|0)},
nW(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d=a.b
if(d==null){s=a.a
s.toString
r=new Float32Array(A.by(s))
b.$2(r,0)
return new A.F(r,e,(a.c&2)!==0?2:0)}s=d.a
q=s.b
p=d.f
o=d.r
r=B.e.aC(q,p,p+o)
for(q=r.length,p=d.d,n=0;n<q;n+=p)b.$2(r,n)
if(q!==o)A.k(A.a0("Invalid sample count",e))
q=s.a
m=s.c
l=s.d
s=s.e
k=d.b
j=d.c
i=d.e
h=d.w
g=d.x
f=d.y
j=A.hO(new A.cE(q,r,m,l,s),(f&1)!==0,k,e,h,(f&4)!==0,p,g,i,o,0,e,j)
o=a.c
s=(o&1)!==0?1:0
return new A.F(e,j,s|((o&2)!==0?2:0))},
r3(a,b,c){var s,r,q,p,o,n,m,l,k,j=c.length
if(j!==b)throw A.b(A.a0("Expected "+b+" gradient colors",null))
s=b*3
r=new Float32Array(s)
for(q=0;q<b;++q){if(!(q<j))return A.a(c,q)
p=A.j(c[q])
for(o=q*3,n=0;n<3;++n){m=o+n
l=B.b.hZ(p,16-8*n)
k=$.ld()
l=B.d.V(B.d.L((l&255)/255,0,1)*255)
if(!(l>=0&&l<256))return A.a(k,l)
l=k[l]
if(!(m<s))return A.a(r,m)
r[m]=l}}return A.nW(a,new A.kg(b,r))},
m5(a,b){var s,r,q,p,o
if(a==null)return b
if(b==null)return a
s=a.a
r=b.a
s=s<r?s:r
r=a.b
q=b.b
r=r<q?r:q
q=a.c
p=b.c
q=q>p?q:p
p=a.d
o=b.d
return new A.bs(s,r,q,p>o?p:o)},
nJ(a){if(isNaN(a)||a<=0)return 0
if(a>=100)return 100
return a},
aV(a){if(isNaN(a)||a<=0)return 0
if(a>=100)return 100
return B.d.V(a)},
c3(a){if(isNaN(a)||a<=0)return 0
if(a>=1)return 255
return B.d.I(a*255+0.5)},
hj(a,b,c,d,e,f,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=!1
if(a.a!=null)if(b.a!=null){if(c.a!=null)if(d.a!=null){s=a1==null?h:a1.a!=null
if(s!==!1){s=a2==null?h:a2.a!=null
if(s!==!1){s=f==null?h:f.a!=null
if(s!==!1){s=a0==null?h:a0.a!=null
s=s!==!1}else s=g}else s=g}else s=g}else s=g
else s=g
g=s}r=A.bZ(d,0)&&A.bZ(a1,0)
q=r&&A.fa(c,100,100)
p=!1
if(q)if(A.fa(a,0,0)){if(f==null&&a0==null)s=A.fa(b,0,0)
else s=A.bZ(f,0)&&A.bZ(a0,0)
p=s}o=g&&e.a!=null
n=A.bZ(e,100)
s=g?1:0
m=q?2:0
l=r?4:0
k=p?8:0
j=o?16:0
i=n?32:0
return new A.ay(a,b,c,d,e,f,a0,a1,a2,s|m|l|k|j|i)},
nu(a,b,c,d,e,f,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=!1
if(a.a!=null)if(b.a!=null){if(c.a!=null)if(d.a!=null){s=a1==null?h:a1.a!=null
if(s!==!1){s=a2==null?h:a2.a!=null
if(s!==!1){s=f==null?h:f.a!=null
if(s!==!1){s=a0==null?h:a0.a!=null
s=s!==!1}else s=g}else s=g}else s=g}else s=g
else s=g
g=s}r=A.bZ(d,0)&&A.bZ(a1,0)
q=r&&A.fa(c,100,100)
p=!1
if(q)if(A.fa(a,0,0)){if(f==null&&a0==null)s=A.fa(b,0,0)
else s=A.bZ(f,0)&&A.bZ(a0,0)
p=s}o=g&&e.a!=null
n=A.bZ(e,100)
s=g?1:0
m=q?2:0
l=r?4:0
k=p?8:0
j=o?16:0
i=n?32:0
return s|m|l|k|j|i},
fa(a,b,c){var s,r=a.a,q=!1
if(r!=null){s=r.length
if(0>=s)return A.a(r,0)
if(r[0]===b){if(1>=s)return A.a(r,1)
r=r[1]===c}else r=q}else r=q
return r},
bZ(a,b){var s
if(a!=null){s=a.a
if(s!=null){if(0>=s.length)return A.a(s,0)
s=s[0]===b}else s=!1}else s=!0
return s},
qh(a,b,c,d,e){return new A.ax(a,b,c,d,e)},
qe(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){return new A.ap(a,b,c,d,e,g,l,m,n,k,j,f,i,h,o)},
jz(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
s=a[0]}else if(s===0)s=B.M
else{s=A.ah(a,t.n)
s.$flags=1
s=s}return s},
lO(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
s=a[0]}else if(s===0)s=B.J
else{s=A.ah(a,t.p)
s.$flags=1
s=s}return s},
nn(a,b){return new A.aZ(a,b)},
kj(a,b,c){if(c>0)return new A.C(a,-b)
if(c<0)return new A.C(-a,b)
return B.be},
cr(a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=null
while(a3 instanceof A.L)a3=a3.a
s=a3 instanceof A.ba
r=s?a3:a2
if(s){r.hP(a4,a5)
return!0}s=a3 instanceof A.bf
q=s?a3:a2
if(s){s=q.a.a
p=q.b
if(!(p<s.length))return A.a(s,p)
return A.cr(s[p],a4,a5,a6)}s=a3 instanceof A.M
r=s?a3:a2
if(s){o=r.gal()
for(s=t.n,p=t.j,n=t.u,m=!1,l=0,q=0,k=0,j=0,i=0;i<o;++i){h=r.a
if(!A.cr(p.b(h)?J.O(n.a(h),i):s.a(h),a4,a6,a5))continue
g=a6[0]
f=a6[1]
e=a6[2]
d=a6[3]
if(!m){j=d
k=e
q=f
l=g
m=!0}else{if(g<l)l=g
if(f<q)q=f
if(e>k)k=e
if(d>j)j=d}}if(!m)return!1
r.c.el(l,q,k,j,a4,a5)
return!0}s=a3 instanceof A.aZ
c=s?a3:a2
if(s){b=c.a
s=b.length
if(s===0)return!1
if(s===1){p=c.b
if(p===3||p===4)return!1
if(0>=s)return A.a(b,0)
return A.cr(b[0],a4,a5,a6)}p=c.b
if(p===3){if(0>=s)return A.a(b,0)
return A.cr(b[0],a4,a5,a6)}if(p===4){if(0>=s)return A.a(b,0)
if(!A.cr(b[0],a4,a6,a5))return!1
l=a6[0]
q=a6[1]
k=a6[2]
j=a6[3]
for(i=1;i<b.length;++i){if(!A.cr(b[i],a4,a6,a5))return!1
a=a6[0]
if(a>l)l=a
s=a6[1]
if(s>q)q=s
a0=a6[2]
if(a0<k)k=a0
a1=a6[3]
if(a1<j)j=a1
if(l>=k||q>=j)return!1}a5.$flags&2&&A.d(a5)
if(0>=4)return A.a(a5,0)
a5[0]=l
if(1>=4)return A.a(a5,1)
a5[1]=q
if(2>=4)return A.a(a5,2)
a5[2]=k
if(3>=4)return A.a(a5,3)
a5[3]=j
return!0}for(m=!1,l=0,q=0,k=0,j=0,i=0;i<b.length;++i){if(!A.cr(b[i],a4,a6,a5))continue
g=a6[0]
f=a6[1]
e=a6[2]
d=a6[3]
if(!m){j=d
k=e
q=f
l=g
m=!0}else{if(g<l)l=g
if(f<q)q=f
if(e>k)k=e
if(d>j)j=d}}if(!m)return!1
a5.$flags&2&&A.d(a5)
if(0>=4)return A.a(a5,0)
a5[0]=l
if(1>=4)return A.a(a5,1)
a5[1]=q
if(2>=4)return A.a(a5,2)
a5[2]=k
if(3>=4)return A.a(a5,3)
a5[3]=j
return!0}j=a3.aB(a4)
if(j==null)return!1
s=j.a
a5.$flags&2&&A.d(a5)
if(0>=4)return A.a(a5,0)
a5[0]=s
s=j.b
if(1>=4)return A.a(a5,1)
a5[1]=s
s=j.c
if(2>=4)return A.a(a5,2)
a5[2]=s
s=j.d
if(3>=4)return A.a(a5,3)
a5[3]=s
return!0},
ns(a,b,c,d,e,f,g,h,i,j,k,l){var s=A.jz(a),r=e?1:0
return new A.al(s,b,c,d,j,r|(f?2:0)|(g&3)<<2|(h&3)<<4,i,l,k)},
rF(a,b){var s,r,q=null,p=new Float32Array(256),o=new Float64Array(8),n=new Float64Array(8),m=new Float64Array(8),l=new Float64Array(8),k=t.N,j=new A.jW(a,a.length,b,p,o,n,m,l,new Float64Array(32),A.B(k,t.dd),A.B(t.ai,t.c),A.mO(k),A.i([],t.lj),A.i([],t.iu))
try{s=j.k8()
p=A.fE(s,B.K,q,q,q,q)
return p}catch(r){p=A.aB(r)
if(p instanceof A.hh)return q
else if(p instanceof A.bo)return q
else throw r}},
qs(a,b){var s,r=B.b.K(b,5)
if(!(r<a.length))return A.a(a,r)
s=a[r]
return(s&31)===(b&31)?s>>>5:0},
kf:function kf(a){this.a=a},
ke:function ke(a,b){this.a=a
this.b=b},
dg:function dg(a,b,c,d,e,f){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.r=null
_.w=e
_.x=f},
i7:function i7(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var _=this
_.a=a
_.d=b
_.x=_.w=_.r=!1
_.y=null
_.as=_.Q=_.z=0
_.ax=_.at=null
_.ay=0/0
_.cy=_.cx=_.CW=_.ch=0
_.db=c
_.dx=d
_.fr=_.dy=0
_.fx=e
_.fy=!1
_.go=f
_.id=0
_.k1=null
_.k2=g
_.k3=0
_.RG=_.R8=_.p4=_.p3=_.p2=_.p1=_.ok=_.k4=null
_.rx=h
_.ry=i
_.to=j
_.x1=k
_.x2=l
_.xr=null
_.y1=m
_.y2=n
_.hx=o
_.cD=p
_.bB=q
_.e_=r
_.e0=s
_.cF=_.cE=null
_.bC=a0
_.cH=_.cG=null
_.e1=a1
_.e2=a2
_.e3=a3
_.cI=_.c_=0
_.cJ=a4
_.cK=a5
_.e4=a6
_.cL=a7
_.c0=0
_.hy=null
_.hz=a8
_.aK=a9
_.aL=b0
_.kp=b1
_.kq=b2
_.kr=b3
_.ks=b4
_.cP=_.cO=_.cN=_.cM=0
_.hA=b5
_.cQ=0
_.aG=null},
i8:function i8(a,b){this.a=a
this.b=b},
i9:function i9(a,b){this.a=a
this.b=b},
ia:function ia(a,b){this.a=a
this.b=b},
ib:function ib(a){this.a=a},
ic:function ic(a){this.a=a},
id:function id(a,b){this.a=a
this.b=b},
ie:function ie(a,b){this.a=a
this.b=b},
hb:function hb(a,b){this.a=a
this.b=b
this.c=0},
cY:function cY(a,b){var _=this
_.a=a
_.b=b
_.c=null
_.d=256
_.e=!1},
at:function at(a,b,c){this.a=a
this.b=b
this.$ti=c},
cN:function cN(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m},
cQ:function cQ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kl:function kl(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p},
kk:function kk(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m},
h_:function h_(a,b,c){this.a=a
this.b=b
this.c=c},
iK:function iK(a){this.a=a},
e:function e(a,b){this.a=a
this.b=b},
ds:function ds(a,b){this.a=a
this.b=b},
h2:function h2(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
jC:function jC(a,b,c,d,e){var _=this
_.a=a
_.b=null
_.c=b
_.d=c
_.e=d
_.f=e
_.y=_.x=_.w=_.r=0},
he:function he(a,b){this.a=a
this.b=b
this.c=$},
bU:function bU(a,b,c){var _=this
_.a=a
_.b=b
_.r=_.f=_.e=_.d=_.c=$
_.x=c
_.y=1
_.Q=_.z=!1
_.at=null
_.ax=!1
_.ch=_.ay=$
_.k3=_.k2=_.k1=_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null},
j0:function j0(){},
j1:function j1(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iN:function iN(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iO:function iO(a,b,c){this.a=a
this.b=b
this.c=c},
iL:function iL(a){this.a=a},
iM:function iM(a){this.a=a},
iS:function iS(a,b,c){this.a=a
this.b=b
this.c=c},
iV:function iV(a,b,c){this.a=a
this.b=b
this.c=c},
iU:function iU(a){this.a=a},
iW:function iW(a,b){this.a=a
this.b=b},
iT:function iT(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iX:function iX(a,b,c){this.a=a
this.b=b
this.c=c},
iQ:function iQ(){},
iR:function iR(){},
iZ:function iZ(a){this.a=a},
iY:function iY(a,b,c){this.a=a
this.b=b
this.c=c},
iP:function iP(a,b){this.a=a
this.b=b},
j_:function j_(){},
j5:function j5(a,b){this.a=a
this.b=b},
jS:function jS(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
j6:function j6(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=0},
jb:function jb(a){this.a=a},
jd:function jd(a,b){this.a=a
this.b=b},
jc:function jc(a,b){this.a=a
this.b=b},
ja:function ja(a){this.a=a},
jk:function jk(){},
jj:function jj(a){this.a=a},
jl:function jl(a){this.a=a},
je:function je(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q},
ji:function ji(a,b){this.a=a
this.b=b},
jf:function jf(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jh:function jh(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
jg:function jg(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
j7:function j7(a,b){this.a=a
this.b=b},
j8:function j8(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
j9:function j9(a,b,c){this.a=a
this.b=b
this.c=c},
cS:function cS(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.e=d},
jm:function jm(a,b){this.a=a
this.b=b
this.c=1},
jR:function jR(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
cj:function cj(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
L:function L(a){this.a=a},
bf:function bf(a,b){this.a=a
this.b=b},
c_:function c_(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=$
_.as=f},
jZ:function jZ(){},
eK:function eK(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.e=$},
j2:function j2(){},
hc:function hc(a,b,c,d){var _=this
_.a=$
_.b=a
_.c=b
_.d=c
_.e=d},
jL:function jL(a,b){this.a=a
this.b=b},
kn:function kn(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kg:function kg(a,b){this.a=a
this.b=b},
bY:function bY(a,b){var _=this
_.b=a
_.c=b
_.f=_.e=_.d=null
_.w=0/0
_.x=!0
_.y=!1
_.a=null},
jQ:function jQ(a,b){this.a=a
this.b=b},
jO:function jO(a,b,c){this.a=a
this.b=b
this.c=c},
jP:function jP(){},
ay:function ay(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=null
_.as=_.Q=0
_.at=0/0},
ax:function ax(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=$},
h7:function h7(a,b,c){this.a=a
this.b=b
this.c=c},
h5:function h5(a,b){this.a=a
this.b=b},
ap:function ap(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=null
_.ch=!1
_.cx=_.CW=0
_.db=null
_.dx=0
_.go=_.fx=_.fr=_.dy=$
_.k2=0/0
_.k3=!1
_.p2=_.p1=_.ok=_.k4=0},
jD:function jD(){},
jE:function jE(){},
jF:function jF(){},
jG:function jG(){},
jy:function jy(){this.d=null
this.f=0/0},
M:function M(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0
_.r=_.f=_.e=null},
aZ:function aZ(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=$
_.w=null
_.x=0/0},
jJ:function jJ(){},
jI:function jI(){},
jx:function jx(){this.c=null
this.d=0/0},
ba:function ba(){},
iG:function iG(){var _=this
_.a=0/0
_.e=_.d=_.c=_.b=0},
ao:function ao(a,b,c,d){var _=this
_.b=null
_.c=a
_.d=b
_.e=c
_.f=d
_.a=null},
aK:function aK(a,b,c,d,e){var _=this
_.b=a
_.c=b
_.d=c
_.e=d
_.f=e
_.a=null},
bd:function bd(a,b,c,d,e,f,g,h,i){var _=this
_.b=a
_.c=b
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=null},
al:function al(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.Q=_.z=null},
hh:function hh(){},
hg:function hg(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
jW:function jW(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=0
_.f=1
_.r=d
_.w=0
_.x=e
_.y=f
_.z=g
_.Q=h
_.as=i
_.at=j
_.ax=k
_.ay=l
_.ch=null
_.CW=!1
_.cx=$
_.cy=m
_.db=n
_.dy=_.dx=null
_.fr=0},
qO(a,b,c){var s,r,q=b+1,p=q+1,o=p<c
if(o){if(!(q<a.length))return A.a(a,q)
s=a[q]===92}else s=!1
if(s)return!0
s=a.length
if(!(q<s))return A.a(a,q)
r=!1
if(a[q]===120)if(o){if(!(p<s))return A.a(a,p)
p=a[p]===34}else p=r
else p=r
if(p){q+=2
for(;;){p=q<c
if(p){if(!(q<s))return A.a(a,q)
o=a[q]
o=o===32||o===9||o===10||o===13}else o=!1
if(!o)break;++q}if(p){if(!(q<s))return A.a(a,q)
p=a[q]===58}else p=!1
if(p){++q
for(;;){p=q<c
if(p){if(!(q<s))return A.a(a,q)
o=a[q]
o=o===32||o===9||o===10||o===13}else o=!1
if(!o)break;++q}if(p){if(!(q<s))return A.a(a,q)
p=a[q]===34}else p=!1
if(p)return!0}}return!1},
ry(a,b,c,d){var s,r
for(s=a.length,r=b;r<c;++r){if(!(r<s))return A.a(a,r)
if(a[r]===34&&A.qO(a,r,d))return!0}return!1},
ti(a){var s=a.length,r=s-4
if(r<=0)return!1
return A.ry(a,0,r,s)},
qg(a,b,c){var s,r,q
if(c===1){if(!(b>=0&&b<a.length))return A.a(a,b)
switch(a[b]){case 97:s="a"
break
case 115:s="s"
break
case 105:s="i"
break
case 110:s="n"
break
case 102:s="f"
break
case 100:s="d"
break
default:s=null
break}return s}if(c===2){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
switch((r<<8|a[q])>>>0){case 26220:s="fl"
break
case 29556:s="st"
break
case 26470:s="gf"
break
case 26483:s="gs"
break
case 29544:s="sh"
break
case 29283:s="rc"
break
case 25964:s="el"
break
case 29554:s="sr"
break
case 26482:s="gr"
break
case 29810:s="tr"
break
case 29805:s="tm"
break
case 29296:s="rp"
break
case 28013:s="mm"
break
case 29284:s="rd"
break
default:s=null
break}return s}return null},
qf(a,b,c){var s,r,q,p,o=null
if(c===1){if(!(b>=0&&b<a.length))return A.a(a,b)
switch(a[b]){case 118:s="v"
break
case 105:s="i"
break
case 111:s="o"
break
case 99:s="c"
break
case 116:s="t"
break
case 115:s="s"
break
case 101:s="e"
break
case 97:s="a"
break
case 107:s="k"
break
case 120:s="x"
break
case 121:s="y"
break
case 112:s="p"
break
case 114:s="r"
break
case 119:s="w"
break
case 104:s="h"
break
case 100:s="d"
break
case 103:s="g"
break
case 108:s="l"
break
case 110:s="n"
break
case 109:s="m"
break
default:s=o
break}return s}if(c===2){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
switch((r<<8|a[q])>>>0){case 29817:s="ty"
break
case 28269:s="nm"
break
case 28014:s="mn"
break
case 27e3:s="ix"
break
case 27507:s="ks"
break
case 26996:s="it"
break
case 29807:s="to"
break
case 29801:s="ti"
break
case 26724:s="hd"
break
case 25197:s="bm"
break
case 29812:s="tt"
break
case 29796:s="td"
break
case 29808:s="tp"
break
case 26992:s="ip"
break
case 28528:s="op"
break
case 26226:s="fr"
break
case 29556:s="st"
break
case 29554:s="sr"
break
case 29805:s="tm"
break
case 25958:s="ef"
break
case 29561:s="sy"
break
case 28788:s="pt"
break
case 27747:s="lc"
break
case 27754:s="lj"
break
case 28012:s="ml"
break
case 28013:s="mm"
break
case 26994:s="ir"
break
case 26995:s="is"
break
case 28530:s="or"
break
case 28531:s="os"
break
case 29559:s="sw"
break
case 29544:s="sh"
break
case 29539:s="sc"
break
case 24943:s="ao"
break
case 25452:s="cl"
break
case 27758:s="ln"
break
case 28272:s="np"
break
case 25966:s="en"
break
case 26980:s="id"
break
case 29547:s="sk"
break
case 29537:s="sa"
break
case 25448:s="ch"
break
case 28271:s="no"
break
default:s=o
break}return s}if(c===3){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
q=a[q]
p=b+2
if(!(p<s))return A.a(a,p)
switch((r<<16|q<<8|a[p])>>>0){case 6579300:s="ddd"
break
case 6909540:s="ind"
break
case 6515064:s="cix"
break
case 6909558:s="inv"
break
case 7171122:s="ml2"
break
case 7628659:s="tgs"
break
default:s=o
break}return s}s=c===6
r=!1
if(s){q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
if(a[b]===108){p=b+1
if(!(p<q))return A.a(a,p)
if(a[p]===97){r=b+5
if(!(r<q))return A.a(a,r)
r=a[r]===115}}}if(r){r=b+2
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=!1
if(a[r]===121){r=b+3
if(!(r>=0&&r<q))return A.a(a,r)
if(a[r]===101){r=b+4
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]===114}else r=p}else r=p
if(r)return"layers"}r=!1
if(s){q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
if(a[b]===115){p=b+1
if(!(p<q))return A.a(a,p)
if(a[p]===104){r=b+5
if(!(r<q))return A.a(a,r)
r=a[r]===115}}}if(r){r=b+2
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=!1
if(a[r]===97){r=b+3
if(!(r>=0&&r<q))return A.a(a,r)
if(a[r]===112){r=b+4
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]===101}else r=p}else r=p
if(r)return"shapes"}r=!1
if(s){q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
if(a[b]===97){p=b+1
if(!(p<q))return A.a(a,p)
if(a[p]===115){r=b+5
if(!(r<q))return A.a(a,r)
r=a[r]===115}}}if(r){r=b+2
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=!1
if(a[r]===115){r=b+3
if(!(r>=0&&r<q))return A.a(a,r)
if(a[r]===101){r=b+4
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]===116}else r=p}else r=p
if(r)return"assets"}r=!1
if(s){s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
if(a[b]===112){q=b+1
if(!(q<s))return A.a(a,q)
if(a[q]===97){r=b+5
if(!(r<s))return A.a(a,r)
r=a[r]===116
s=r}else s=r}else s=r}else s=r
if(s){s=b+2
r=a.length
if(!(s>=0&&s<r))return A.a(a,s)
q=!1
if(a[s]===114){s=b+3
if(!(s>=0&&s<r))return A.a(a,s)
if(a[s]===101){s=b+4
if(!(s>=0&&s<r))return A.a(a,s)
s=a[s]===110}else s=q}else s=q
if(s)return"parent"}s=!1
if(c===5){r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
if(a[b]===114){q=b+1
if(!(q<r))return A.a(a,q)
if(a[q]===101){s=b+4
if(!(s<r))return A.a(a,s)
s=a[s]===100}}}if(s){s=b+2
r=a.length
if(!(s>=0&&s<r))return A.a(a,s)
if(a[s]===102){s=b+3
if(!(s>=0&&s<r))return A.a(a,s)
s=a[s]===73}else s=!1
if(s)return"refId"}s=!1
if(c===4){r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
if(a[b]===109){q=b+1
if(!(q<r))return A.a(a,q)
if(a[q]===111){q=b+2
if(!(q<r))return A.a(a,q)
if(a[q]===100){s=b+3
if(!(s<r))return A.a(a,s)
s=a[s]===101}}}}if(s)return"mode"
return o},
aE:function aE(a,b,c){this.a=a
this.b=b
this.c=c},
cc:function cc(a,b,c){this.a=a
this.b=b
this.c=c},
b5:function b5(a,b){this.a=a
this.b=b},
ca:function ca(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
cb:function cb(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
jH:function jH(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=0
_.f=d
_.r=e
_.w=null
_.x=0
_.y=null
_.Q=_.z=0
_.as=f
_.at=g},
fV:function fV(a,b,c){this.a=a
this.b=b
this.c=c},
dY:function dY(a,b){this.a=a
this.b=b},
e_:function e_(a,b){this.a=a
this.b=b},
c5:function c5(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
ho(a,b){var s,r,q,p
if(a===b)return!0
s=a.length
r=b.length
if(s!==r)return!1
for(q=0;q<s;++q){p=a[q]
if(!(q<r))return A.a(b,q)
if(!J.n(p,b[q]))return!1}return!0},
mQ(a,b,c,d,e,f){var s=A.cG(c,t.q),r=e.length===0?B.a0:A.cG(e,t.i)
s=new A.bJ(a,b,d,s,r,J.cy(f)?B.a1:A.cG(f,t.y))
s.i7(a,b,c,d,e,f)
return s},
mF(a){var s=a.length===0?B.a2:A.cG(a,t.g6)
return s.length===0?B.H:new A.dZ(null,s)},
pb(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=null,a2=A.i([],t.e)
for(s=t.j,r=J.fi(a3,s),q=r.$ti,r=new A.bG(r,r.gl(0),q.i("bG<D.E>")),p=t.y,o=t.bB,n=t.q,m=t.ad,l=t.nK,k=t.N,q=q.i("D.E");r.u();){j=r.d
if(j==null)j=q.a(j)
i=J.A(j)
h=J.fi(s.a(i.h(j,1)),k)
switch(A.lk(B.aB,A.E(i.h(j,0)),l)){case B.A:if(h.gl(0)===0)A.k(A.af())
if(h.gl(0)>1)A.k(A.e2())
g=h.h(0,0)
if(g.length===0)A.k(A.a0("Empty slot ID",a1))
f=A.fD([g],!1,k)
f.$flags=3
g=new A.bI(B.A,f,a1)
break
case B.R:g=B.aL
break
case B.P:if(h.gl(0)===0)A.k(A.a0("Empty key path",a1))
f=A.fD(h,!1,k)
f.$flags=3
g=new A.bI(B.P,f,a1)
break
case B.Q:g=A.j(i.h(j,2))
if(g<0||g>16777215)A.k(A.ac(g,0,16777215,"rgb",a1))
g=new A.bI(B.Q,B.a3,g)
break
default:g=a1}e=A.lk(B.aE,A.E(i.h(j,3)),o)
d=J.fi(s.a(i.h(j,5)),n)
c=A.lk(B.aH,A.E(i.h(j,4)),m)
b=J.fi(s.a(i.h(j,6)),n)
a=b.$ti
a0=a.i("au<D.E,h>")
b=A.ah(new A.au(b,a.i("h(D.E)").a(new A.hG()),a0),a0.i("an.E"))
B.a.k(a2,A.mQ(g,e,d,c,b,J.fi(s.a(i.h(j,7)),p)))}return A.mF(a2)},
ar:function ar(a,b){this.a=a
this.b=b},
c7:function c7(a,b){this.a=a
this.b=b},
bH:function bH(a,b){this.a=a
this.b=b},
bI:function bI(a,b,c){this.a=a
this.b=b
this.c=c},
bJ:function bJ(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dZ:function dZ(a,b){this.a=a
this.b=b},
hH:function hH(){},
hG:function hG(){},
p7(a){return new A.dT(a)},
hO(a,b,c,d,e,f,g,h,i,j,k,l,m){var s,r,q,p
if(l==null?A.lt(a.b,k,j):l)s=d==null?A.ph(a.e.a):d
else s=!1
r=b?1:0
q=s?2:0
p=h<0||m<2?null:A.aY(c,null,!1,t.oi)
return new A.hN(a,c,m,g,i,k,j,e,h,r|q|0,p)},
lt(a,b,c){var s,r,q,p,o,n,m,l,k,j=b+c,i=j-3
for(s=a.length,r=b;r<i;){if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=r+1
if(!(p<s))return A.a(a,p)
o=a[p]
p=r+2
if(!(p<s))return A.a(a,p)
n=a[p]
p=r+3
if(!(p<s))return A.a(a,p)
m=a[p]
if(!isFinite(q)||Math.abs(q)>1e18||!isFinite(o)||Math.abs(o)>1e18||!isFinite(n)||Math.abs(n)>1e18||!isFinite(m)||Math.abs(m)>1e18)return!1
r+=4}for(;r<j;r=l){l=r+1
if(!(r>=0&&r<s))return A.a(a,r)
k=a[r]
if(!isFinite(k)||Math.abs(k)>1e18)return!1}return!0},
ph(a){var s,r,q=a.length
for(s=1;s<q;s+=2){r=a[s]
if(!isFinite(r)||Math.abs(r)>1e15)return!1}return!0},
pi(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=a.length
if(!(b>=0&&b<c))return A.a(a,b)
s=a[b]
r=b+1
if(!(r<c))return A.a(a,r)
q=a[r]
r=b+2
if(!(r<c))return A.a(a,r)
p=a[r]
r=b+3
if(!(r<c))return A.a(a,r)
o=a[r]
if(s===q&&p===o)return a0
n=3*s
c=3*p
m=c-6*s
l=1-c+n
for(c=3*l,r=2*m,k=a0,j=0,i=1,h=0;h<16;++h){g=(l*k+m)*k*k+n*k-a0
if(Math.abs(g)<1e-7)break
if(g>0)i=k
else j=k
f=c*k*k+r*k+n
e=Math.abs(f)>1e-7?k-g/f:-1
k=e>j&&e<i?e:(j+i)*0.5}d=1-k
c=3*d
return c*d*k*q+c*k*k*o+k*k*k},
ez(a){if(a>34028234663852886e22)return 34028234663852886e22
if(a<-34028234663852886e22)return-34028234663852886e22
return isNaN(a)?0:a},
dl(a,b,c){var s
if(a===b)return a
s=a+(b-a)*c
if(s>34028234663852886e22)return 34028234663852886e22
if(s<-34028234663852886e22)return-34028234663852886e22
return isNaN(s)?a:s},
q4(a){var s,r,q,p,o=a.length
if(o===1){if(0>=o)return A.a(a,0)
s=a[0]
if(s===0)return $.V()
if(s===100)return $.aP()
if(s===1)return $.d6()}else if(o===2){if(0>=o)return A.a(a,0)
r=a[0]
if(1>=o)return A.a(a,1)
q=a[1]
if(r===0&&q===0)return $.b1()
if(r===100&&q===100)return $.cw()}p=new Float32Array(A.by(a))
return new A.F(p,null,0)},
ey(a,b){return new A.F(a,null,b?2:0)},
q1(){var s,r,q,p=new Float32Array(256)
for(s=0;s<256;++s){r=s/255
q=r<=0.04045?r/12.92:Math.pow((r+0.055)/1.055,2.4)
if(!(s<256))return A.a(p,s)
p[s]=q}return p},
q0(){var s,r,q,p=new Float32Array(4097)
for(s=0;s<=4096;++s){r=s/4096
q=r<=0.0031308?r*12.92:Math.pow(r,0.4166666666666667)*1.055-0.055
if(!(s<4097))return A.a(p,s)
p[s]=q}return p},
lJ(a){var s,r,q,p
if(a<=0)return 0
if(a>=1)return 1
if(a<=0.0031308)return a*12.92
s=a*4096
r=B.d.b0(s)
if(r>=4096)return 1
q=$.mm()
if(!(r>=0))return A.a(q,r)
p=q[r]
return p+(q[r+1]-p)*(s-r)},
nf(a){var s
if(!(a>0))s=0
else s=a>=1?1:a
return s},
ne(a,b,c,d,e){var s,r,q
for(s=a.length;d+1<e;){r=B.b.K(d+e,1)
q=b+r
if(!(q>=0&&q<s))return A.a(a,q)
if(a[q]<=c)d=r
else e=r}return d},
q3(a,b,c,d,e,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=e-3
for(s=a.length,r=b.$flags|0,q=d,p=c,o=0;o<f;){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
m=p+1
if(!(m<s))return A.a(a,m)
l=a[m]
m=p+2
if(!(m<s))return A.a(a,m)
k=a[m]
m=p+3
if(!(m<s))return A.a(a,m)
j=a[m]
if(!(q>=0&&q<s))return A.a(a,q)
m=a[q]
r&2&&A.d(b)
i=b.length
if(!(o<i))return A.a(b,o)
b[o]=n+(m-n)*a0
m=o+1
h=q+1
if(!(h<s))return A.a(a,h)
h=a[h]
if(!(m<i))return A.a(b,m)
b[m]=l+(h-l)*a0
h=o+2
m=q+2
if(!(m<s))return A.a(a,m)
m=a[m]
if(!(h<i))return A.a(b,h)
b[h]=k+(m-k)*a0
m=o+3
h=q+3
if(!(h<s))return A.a(a,h)
h=a[h]
if(!(m<i))return A.a(b,m)
b[m]=j+(h-j)*a0
o+=4
p+=4
q+=4}for(;o<e;++o,++p,++q){if(!(p>=0&&p<s))return A.a(a,p)
g=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
m=a[q]
r&2&&A.d(b)
if(!(o<b.length))return A.a(b,o)
b[o]=g+(m-g)*a0}},
q2(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=e-3
for(s=a.length,r=b.$flags|0,q=d,p=c,o=0;o<j;){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
n=A.dl(n,a[q],f)
r&2&&A.d(b)
m=b.length
if(!(o<m))return A.a(b,o)
b[o]=n
n=o+1
l=p+1
if(!(l<s))return A.a(a,l)
l=a[l]
k=q+1
if(!(k<s))return A.a(a,k)
k=A.dl(l,a[k],f)
if(!(n<m))return A.a(b,n)
b[n]=k
k=o+2
n=p+2
if(!(n<s))return A.a(a,n)
n=a[n]
l=q+2
if(!(l<s))return A.a(a,l)
l=A.dl(n,a[l],f)
if(!(k<m))return A.a(b,k)
b[k]=l
l=o+3
k=p+3
if(!(k<s))return A.a(a,k)
k=a[k]
n=q+3
if(!(n<s))return A.a(a,n)
n=A.dl(k,a[n],f)
if(!(l<m))return A.a(b,l)
b[l]=n
o+=4
p+=4
q+=4}for(;o<e;++o,++p,++q){if(!(p>=0&&p<s))return A.a(a,p)
n=a[p]
if(!(q>=0&&q<s))return A.a(a,q)
n=A.dl(n,a[q],f)
r&2&&A.d(b)
if(!(o<b.length))return A.a(b,o)
b[o]=n}},
dT:function dT(a){var _=this
_.a=a
_.b=-1
_.d=_.c=0},
cE:function cE(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null},
hN:function hN(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
F:function F(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=null
_.f=0
_.r=0/0},
f4:function f4(a,b){this.a=a
this.b=b},
kC(a){var s,r,q,p,o,n,m=[],l=[]
for(s=a.length,r=t.D,q=t.a,p=0;p<a.length;a.length===s||(0,A.a9)(a),++p){o=a[p]
A:{if(r.b(o)){m.push(q.a(o.buffer))
n=o
break A}if(A.o(o)){n=o
break A}if(typeof o=="number"){n=o
break A}if(typeof o=="string"){n=o
break A}if(A.bg(o)){n=o
break A}if(o==null){n=null
break A}n=A.k(A.a0("Unsupported raster worker field",null))}l.push(n)}return new A.C(l,m)},
rW(f5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4=null
A:{s=t.iK.b(f5)
r=f4
q=f4
p=!1
o=f4
n=!1
m=f4
l=!1
k=f4
j=!1
i=f4
h=!1
g=f4
f=!1
e=f4
d=!1
c=f4
b=!1
a=f4
a0=!1
a1=f4
a2=!1
a3=f4
a4=f4
a5=f4
a6=f4
a7=f4
a8=f4
a9=f4
b0=f4
b1=f4
b2=f4
b3=f4
b4=!1
if(s){b5=f5.a
b6=b5[0]
b7=0===b6
if(b7){r=b5[9]
p=A.o(r)
if(p){A.j(r)
q=b5[2]
n=typeof q=="string"
if(n){A.E(q)
o=b5[7]
b8=t.D
if(b8.b(o)){b8.a(o)
b9=b5[11]
l=A.bg(b9)
if(l){A.az(b9)
m=b5[1]
j=A.o(m)
if(j){A.j(m)
k=b5[12]
h=A.o(k)
if(h){A.j(k)
i=b5[8]
f=A.o(i)
if(f){A.j(i)
g=b5[6]
d=A.o(g)
if(d){A.j(g)
e=b5[5]
b=A.o(e)
if(b){A.j(e)
c=b5[10]
a0=A.o(c)
if(a0){A.j(c)
a=b5[3]
a2=A.o(a)
if(a2){A.j(a)
a1=b5[4]
b4=A.o(a1)
b3=a}b2=c}b1=e}b0=g}a9=i}a8=k}a7=m}a6=b9}a5=o}a4=q}a3=r}}}else{b6=f4
b7=!1}if(b4){b4=[0,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,A.j(a2?a1:f5.a[4])]
break A}c0=f4
c1=!1
a3=f4
a4=f4
c2=f4
c3=f4
a5=f4
a6=f4
c4=f4
a7=f4
a8=f4
c5=f4
c6=f4
a9=f4
b0=f4
b1=f4
b2=f4
b3=f4
c7=f4
c8=f4
c9=f4
d0=f4
d1=f4
d2=f4
b4=!1
if(t.es.b(f5)){d3=!0
d4=!0
d5=!0
if(s)b5=b6
else{b6=f5.a[0]
b5=b6
s=!0}if(4===b5){if(b7)b5=r
else{r=f5.a[14]
b5=r
b7=d3}if(A.o(b5)){if(b7)b5=r
else{r=f5.a[14]
b5=r
b7=d3}A.j(b5)
if(p)b8=q
else{q=f5.a[7]
b8=q
p=d4}if(typeof b8=="string"){if(p)b8=q
else{q=f5.a[7]
b8=q
p=d4}A.E(b8)
d6=f5.a
d7=d6[18]
if(A.o(d7)){A.j(d7)
d8=d6[16]
if(A.o(d8)){A.j(d8)
if(n)d9=o
else{o=d6[12]
d9=o
n=!0}e0=t.D
if(e0.b(d9)){a5=e0.a(n?o:d6[12])
e1=d6[22]
if(A.o(e1)){A.j(e1)
e2=d6[1]
if(A.o(e2)){A.j(e2)
if(l)d9=m
else{m=d6[6]
d9=m
l=!0}if(A.o(d9)){a7=A.j(l?m:d6[6])
if(j)d9=k
else{k=d6[23]
d9=k
j=d5}if(A.o(d9)){if(j)d9=k
else{k=d6[23]
d9=k
j=d5}A.j(d9)
e3=d6[19]
if(A.o(e3)){A.j(e3)
e4=d6[17]
if(A.o(e4)){A.j(e4)
if(h)e0=i
else{i=d6[13]
e0=i
h=!0}if(A.o(e0)){a9=A.j(h?i:d6[13])
if(f)e0=g
else{g=d6[11]
e0=g
f=!0}if(A.o(e0)){b0=A.j(f?g:d6[11])
if(d)e0=e
else{e=d6[10]
e0=e
d=!0}if(A.o(e0)){b1=A.j(d?e:d6[10])
if(b)e0=c
else{c=d6[20]
e0=c
b=!0}if(A.o(e0)){b2=A.j(b?c:d6[20])
if(a0)e0=a
else{a=d6[8]
e0=a
a0=!0}if(A.o(e0)){b3=A.j(a0?a:d6[8])
if(a2)e0=a1
else{a1=d6[9]
e0=a1
a2=!0}if(A.o(e0)){c7=A.j(a2?a1:d6[9])
e5=d6[4]
if(A.o(e5)){A.j(e5)
e6=d6[5]
if(A.o(e6)){A.j(e6)
e7=d6[3]
if(A.o(e7)){A.j(e7)
e8=d6[2]
if(A.o(e8)){A.j(e8)
e9=d6[21]
c1=A.o(e9)
if(c1){A.j(e9)
c0=d6[15]
b4=t.nh.b(c0)
d2=e9}d1=e8}d0=e7}c9=e6}c8=e5}}}}}}}c6=e4}c5=e3}a8=d9}}c4=e2}a6=e1}}c3=d8}c2=d7}a4=b8}a3=b5}}}if(b4){b4=c1?c0:f5.a[15]
b4=[4,a3,a4,c2,c3,a5,a6,c4,a7,a8,c5,c6,a9,b0,b1,b2,b3,c7,c8,c9,d0,d1,d2,t.nh.a(b4)]
break A}f0=f4
f1=!1
a3=f4
b4=!1
if(t.e2.b(f5)){d3=!0
if(s)b5=b6
else{b6=f5.a
b5=b6
s=!0}if(1===b5){if(b7)b5=r
else{r=f5.c
b5=r
b7=d3}f1=A.o(b5)
if(f1){if(b7)b5=r
else{r=f5.c
b5=r
b7=d3}A.j(b5)
f0=f5.b
b4=typeof f0=="string"
a3=b5}}}if(b4){b4=[1,a3,A.E(f1?f0:f5.b)]
break A}f2=f4
f3=!1
a3=f4
b4=!1
if(t.c6.b(f5)){if(s)b5=b6
else{b6=f5.a
b5=b6
s=!0}if(3===b5){if(b7)b5=r
else{r=f5.c
b5=r
b7=!0}f3=A.o(b5)
if(f3){a3=A.j(b7?r:f5.c)
f2=f5.b
b4=typeof f2=="string"}}}if(b4){b4=[3,a3,A.E(f3?f2:f5.b)]
break A}a4=f4
b4=!1
if(t.b1.b(f5))if(2===(s?b6:f5.a)){if(p)b5=q
else{q=f5.b
b5=q
p=!0}if(typeof b5=="string"){a4=A.E(p?q:f5.b)
if(j)b4=k
else{k=f5.c
b4=k
j=!0}b4=A.o(b4)}}if(b4){b4=[2,a4,A.j(j?k:f5.c)]
break A}b4=A.k(A.a0("Unsupported raster worker reply",f4))}return A.kC(b4)},
eF:function eF(a){this.a=a},
md(a,b,c){var s
if(c<=0||b<=1)return 0
s=b-1
return B.b.L(B.d.b0(Math.min(a*c,s)),0,s)},
o4(a,b,c,d,e,f){var s=Math.max(0,c-1),r=Math.max(0,d-1),q=Math.min(a,e+2),p=Math.min(b,f+2),o=a<=64?8:32,n=b<=64?8:32,m=Math.min(a,B.b.a4(q-s+o-1,o)*o),l=Math.min(b,B.b.a4(p-r+n-1,n)*n)
return new A.f_([l,m,Math.min(s,a-m),Math.min(r,b-l)])},
tl(b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9={},b0=t.S,b1=A.i([],t.fK),b2=t.k2,b3=A.i([],b2),b4=A.i([],b2),b5=A.i([],b2),b6=A.i([],b2),b7=A.i([],b2)
b2=A.i([],b2)
s=t.fa
r=A.i([],s)
q=A.i([],t.n1)
p=A.i([],t.mQ)
o=A.i([],t.fe)
n=t.t
m=A.i([],n)
n=A.i([],n)
l=t.ff
k=A.i([],l)
j=A.i([],l)
l=A.i([],l)
i=A.i([],t.dI)
s=A.i([],s)
h=new Float64Array(4)
g=new Float64Array(4)
f=new Uint8Array(65)
e=new Float64Array(32)
d=new Int32Array(32)
c=new Int32Array(128)
b=A.i([],t.gs)
a=$.q!=null
a0=new A.i7(new A.ik(256,a,!1,!1),null,new A.Z(t.ng),A.B(b0,t.fd),4194304,b1,new A.Z(t.bR),b3,b4,b5,b6,b7,b2,r,q,p,o,m,n,k,j,l,i,new A.Z(t.hf),new A.Z(t.dl),new A.Z(t.eG),A.B(b0,t.pi),s,h,g,f,e,d,c,b)
b1=t.N
a1=A.B(b1,b1)
b2=new Uint8Array(36)
b3=new Uint8Array(16)
b4=new Uint8Array(65536)
b5=new Uint32Array(0)
b6=new Uint8Array(0)
b7=new Uint32Array(0)
s=new Uint8Array(0)
a2=new A.hA(null,6,A.B(b1,t.aP),A.mO(b1),A.B(b1,t.bQ),b2,b3,b4,b5,b6,b7,s)
b2=new Int32Array(16384)
a3=new A.hQ(b2,new Uint8Array(131072))
a4=A.B(b1,t.i3)
a9.a=a9.b=null
a5=A.B(b1,t.hs)
a6=A.B(b1,b0)
a7=new A.il()
$.mk()
b0=$.lC.$0()
a7.a=b0
a7.b=null
a8=A.hZ(65536)
a9.c=new Uint32Array(0)
a9.d=a9.e=a9.f=0
a9.r=new Uint8Array(0)
a9.w=new Uint32Array(0)
a9.x=null
b0=new A.kW(a7)
b1=new A.kV(a9,a8)
b2=new A.kY(a8)
b3=new A.kZ(a9,a8)
b4=new A.la(a4,a6,a5)
b5=new A.l1(a4,a5,a2,a6,a0)
b6=new A.l9(a1,b8)
b7=b8.a
new A.dq(b7,A.m(b7).i("dq<1>")).kG(new A.kS(a9,a2,a4,a5,a6,a0,a8,b8,new A.l0(a4,a0,a5,a6,a1),a1,b4,b1,b2,b3,b5,b6,a7,b0,a3,new A.l3(b8,a2,new A.kU(),new A.kX(),b3,b5,b1,a8,b4,a4,b6,a3,a7,a0,b0,b2),new A.l8(a9,new Int32Array(7),new A.l_(a9,a0),b8,a8,new A.l2(a9,a4,a5,a6,a0),a2,b1,a4,b6,b4,a7,a0,b3)))},
kW:function kW(a){this.a=a},
kV:function kV(a,b){this.a=a
this.b=b},
kY:function kY(a){this.a=a},
kU:function kU(){},
kX:function kX(){},
kZ:function kZ(a,b){this.a=a
this.b=b},
l_:function l_(a,b){this.a=a
this.b=b},
l2:function l2(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
la:function la(a,b,c){this.a=a
this.b=b
this.c=c},
lb:function lb(a,b){this.a=a
this.b=b},
l1:function l1(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
l0:function l0(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
l9:function l9(a,b){this.a=a
this.b=b},
l8:function l8(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n},
l3:function l3(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p},
l7:function l7(a){this.a=a},
l5:function l5(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
l4:function l4(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
l6:function l6(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
kS:function kS(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1},
kT:function kT(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
bs:function bs(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
od(a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
if(a5===0)return
b0.ag(a6)
s=a7?a5:a5-1
if(!a8){r=a4.length
if(b1){if(0>=r)return A.a(a4,0)
q=a4[0]
if(1>=r)return A.a(a4,1)
p=a4[1]
b0.A(b2*q+b4*p+b6,b3*q+b5*p+b7)
for(o=1;o<=s;++o,p=f,q=g){n=(o-1)*6
m=(o===a5?0:o)*6
l=n+4
if(!(l>=0&&l<r))return A.a(a4,l)
k=a4[l]
l=n+5
if(!(l>=0&&l<r))return A.a(a4,l)
j=a4[l]
l=m+2
if(!(l<r))return A.a(a4,l)
i=a4[l]
l=m+3
if(!(l<r))return A.a(a4,l)
h=a4[l]
if(!(m<r))return A.a(a4,m)
g=a4[m]
l=m+1
if(!(l<r))return A.a(a4,l)
f=a4[l]
l=Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001
e=b2*g+b4*f
d=b3*g+b5*f
if(l)b0.A(e+b6,d+b7)
else{if(!(n>=0&&n<r))return A.a(a4,n)
c=a4[n]+k
l=n+1
if(!(l<r))return A.a(a4,l)
b=a4[l]+j
a=g+i
a0=f+h
b0.a6(b2*q+b4*p+b6,b3*q+b5*p+b7,b2*c+b4*b+b6,b3*c+b5*b+b7,b2*a+b4*a0+b6,b3*a+b5*a0+b7,e+b6,d+b7,a9)}}}else{if(0>=r)return A.a(a4,0)
q=a4[0]
if(1>=r)return A.a(a4,1)
p=a4[1]
b0.A(q,p)
for(o=1;o<=s;++o,p=f,q=g){n=(o-1)*6
m=(o===a5?0:o)*6
l=n+4
if(!(l>=0&&l<r))return A.a(a4,l)
k=a4[l]
l=n+5
if(!(l>=0&&l<r))return A.a(a4,l)
j=a4[l]
l=m+2
if(!(l<r))return A.a(a4,l)
i=a4[l]
l=m+3
if(!(l<r))return A.a(a4,l)
h=a4[l]
if(!(m<r))return A.a(a4,m)
g=a4[m]
l=m+1
if(!(l<r))return A.a(a4,l)
f=a4[l]
if(Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001)b0.A(g,f)
else{if(!(n>=0&&n<r))return A.a(a4,n)
l=a4[n]
e=n+1
if(!(e<r))return A.a(a4,e)
b0.a6(q,p,l+k,a4[e]+j,g+i,f+h,g,f,a9)}}}}else if(b1){r=(a7?0:a5-1)*6
l=a4.length
if(!(r>=0&&r<l))return A.a(a4,r)
q=a4[r];++r
if(!(r<l))return A.a(a4,r)
p=a4[r]
b0.A(b2*q+b4*p+b6,b3*q+b5*p+b7)
for(o=1;o<=s;++o,p=f,q=g){a1=a5-o
if(a7){a2=B.b.aj(a1+1,a5)
a3=B.b.aj(a1,a5)
a1=a2}else a3=a1-1
n=a1*6
m=a3*6
r=n+2
if(!(r>=0&&r<l))return A.a(a4,r)
k=a4[r]
r=n+3
if(!(r>=0&&r<l))return A.a(a4,r)
j=a4[r]
r=m+4
if(!(r>=0&&r<l))return A.a(a4,r)
i=a4[r]
r=m+5
if(!(r>=0&&r<l))return A.a(a4,r)
h=a4[r]
if(!(m>=0&&m<l))return A.a(a4,m)
g=a4[m]
r=m+1
if(!(r<l))return A.a(a4,r)
f=a4[r]
r=Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001
e=b2*g+b4*f
d=b3*g+b5*f
if(r)b0.A(e+b6,d+b7)
else{if(!(n>=0&&n<l))return A.a(a4,n)
c=a4[n]+k
r=n+1
if(!(r<l))return A.a(a4,r)
b=a4[r]+j
a=g+i
a0=f+h
b0.a6(b2*q+b4*p+b6,b3*q+b5*p+b7,b2*c+b4*b+b6,b3*c+b5*b+b7,b2*a+b4*a0+b6,b3*a+b5*a0+b7,e+b6,d+b7,a9)}}}else{r=(a7?0:a5-1)*6
l=a4.length
if(!(r>=0&&r<l))return A.a(a4,r)
q=a4[r];++r
if(!(r<l))return A.a(a4,r)
p=a4[r]
b0.A(q,p)
for(o=1;o<=s;++o,p=f,q=g){a1=a5-o
if(a7){a2=B.b.aj(a1+1,a5)
a3=B.b.aj(a1,a5)
a1=a2}else a3=a1-1
n=a1*6
m=a3*6
r=n+2
if(!(r>=0&&r<l))return A.a(a4,r)
k=a4[r]
r=n+3
if(!(r>=0&&r<l))return A.a(a4,r)
j=a4[r]
r=m+4
if(!(r>=0&&r<l))return A.a(a4,r)
i=a4[r]
r=m+5
if(!(r>=0&&r<l))return A.a(a4,r)
h=a4[r]
if(!(m>=0&&m<l))return A.a(a4,m)
g=a4[m]
r=m+1
if(!(r<l))return A.a(a4,r)
f=a4[r]
if(Math.abs(k)<=0.0001&&Math.abs(j)<=0.0001&&Math.abs(i)<=0.0001&&Math.abs(h)<=0.0001)b0.A(g,f)
else{if(!(n>=0&&n<l))return A.a(a4,n)
r=a4[n]
e=n+1
if(!(e<l))return A.a(a4,e)
b0.a6(q,p,r+k,a4[e]+j,g+i,f+h,g,f,a9)}}}b0.ab()},
ob(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
for(s=0,r=0;r<a3.r;++r){q=a3.c
if(!(r<q.length))return A.a(q,r)
p=q[r]
q=a3.d
if(!(r<q.length))return A.a(q,r)
o=q[r]
n=o-p
if(n<2)continue
q=a3.e
if(!(r<q.length))return A.a(q,r)
m=q[r]===1
l=m?n:n-1
k=a7.b7(l+1)
k.$flags&2&&A.d(k)
q=k.length
if(0>=q)return A.a(k,0)
k[0]=0
for(j=0;j<l;j=h){i=p+j
h=j+1
g=p+B.b.aj(h,n)
if(!(j<q))return A.a(k,j)
f=k[j]
e=a3.a
d=e.length
if(!(g>=0&&g<d))return A.a(e,g)
c=e[g]
if(!(i>=0&&i<d))return A.a(e,i)
e=c-e[i]
c=a3.b
d=c.length
if(!(g<d))return A.a(c,g)
b=c[g]
if(!(i<d))return A.a(c,i)
c=b-c[i]
c=Math.sqrt(e*e+c*c)
k.$flags&2&&A.d(k)
if(!(h<q))return A.a(k,h)
k[h]=f+c}if(!(l<q))return A.a(k,l)
a=k[l]
a0=Math.max(0,a4-s)
a1=Math.min(a,a5-s)
if(a1>a0+1e-7)if(m&&a0<=1e-7&&a1>=a-1e-7){a6.ag(!0)
for(a2=p;a2<o;++a2){q=a3.a
if(!(a2>=0&&a2<q.length))return A.a(q,a2)
q=q[a2]
f=a3.b
if(!(a2<f.length))return A.a(f,a2)
a6.A(q,f[a2])}a6.ab()}else A.kd(a3,p,n,m,k,l,a0,a1,a6,!1,!1)
s+=a
if(s>=a5)break}},
kd(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a5-1
for(s=a4.length,r=0;r<a;){q=B.b.K(r+a,1)
p=q+1
if(!(p<s))return A.a(a4,p)
if(a4[p]<=a6)r=p
else a=q}if(!a9)a8.ag(!1)
o=a1+r
p=r+1
n=a1+B.b.aj(p,a2)
if(!(p>=0&&p<s))return A.a(a4,p)
p=a4[p]
if(!(r>=0&&r<s))return A.a(a4,r)
m=a4[r]
l=p-m
k=l<=1e-12?0:B.d.L((a6-m)/l,0,1)
p=a0.a
m=p.length
if(!(o>=0&&o<m))return A.a(p,o)
j=p[o]
if(!(n>=0&&n<m))return A.a(p,n)
p=p[n]
m=a0.b
i=m.length
if(!(o<i))return A.a(m,o)
h=m[o]
if(!(n<i))return A.a(m,n)
a8.A(j+(p-j)*k,h+(m[n]-h)*k)
for(g=r;g<a5;g=f){f=g+1
if(!(f<s))return A.a(a4,f)
e=a4[f]
d=a1+g
c=a1+B.b.aj(f,a2)
if(a7<=e+1e-9){if(!(g<s))return A.a(a4,g)
p=a4[g]
b=e-p
s=b<=1e-12?0:B.d.L((a7-p)/b,0,1)
p=a0.a
m=p.length
if(!(d>=0&&d<m))return A.a(p,d)
j=p[d]
if(!(c>=0&&c<m))return A.a(p,c)
p=p[c]
m=a0.b
i=m.length
if(!(d<i))return A.a(m,d)
h=m[d]
if(!(c<i))return A.a(m,c)
a8.A(j+(p-j)*s,h+(m[c]-h)*s)
break}p=a0.a
if(!(c>=0&&c<p.length))return A.a(p,c)
p=p[c]
m=a0.b
if(!(c<m.length))return A.a(m,c)
a8.A(p,m[c])}if(!b0)a8.ab()},
rU(b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=b2.length
if(b0===0||!isFinite(b3)||b3<=0||!isFinite(b4))return
s=B.d.aj(b4,b3)
r=b0-1
q=s
p=0
for(;;){if(!(p<b0))return A.a(b2,p)
o=b2[p]
if(!(q>=o&&p<r))break;++p
q-=o}for(n=0;n<b1.r;++n){r=b1.c
if(!(n<r.length))return A.a(r,n)
m=r[n]
r=b1.d
if(!(n<r.length))return A.a(r,n)
l=r[n]
k=l-m
if(k<2)continue
r=b1.e
if(!(n<r.length))return A.a(r,n)
j=r[n]===1
i=j?k:k-1
h=b6.b7(i+1)
h.$flags&2&&A.d(h)
r=h.length
if(0>=r)return A.a(h,0)
h[0]=0
for(g=0;g<i;g=e){f=m+g
e=g+1
d=m+B.b.aj(e,k)
if(!(g<r))return A.a(h,g)
o=h[g]
c=b1.a
b=c.length
if(!(d>=0&&d<b))return A.a(c,d)
a=c[d]
if(!(f>=0&&f<b))return A.a(c,f)
c=a-c[f]
a=b1.b
b=a.length
if(!(d<b))return A.a(a,d)
a0=a[d]
if(!(f<b))return A.a(a,f)
a=a0-a[f]
a=Math.sqrt(c*c+a*a)
if(!(e<r))return A.a(h,e)
h[e]=o+a}if(!(i<r))return A.a(h,i)
a1=h[i]
if(a1<=1e-7)continue
if(a1+b3<=a1)continue
a2=b2[p]-q
if(a2<0)a2=0
for(r=a1-1e-7,a3=p,a4=0,a5=0,a6=0;a4<r;){a7=Math.min(a1,a4+a2)
if((a3&1)===0)if(a7>a4+1e-7)if(j&&a4===0){if(a7===a1){b5.ag(!0)
for(a8=m;a8<l;++a8){r=b1.a
if(!(a8>=0&&a8<r.length))return A.a(r,a8)
r=r[a8]
o=b1.b
if(!(a8<o.length))return A.a(o,a8)
b5.A(r,o[a8])}b5.ab()
break}a5=a7}else{a9=a5>0&&a7===a1
A.kd(b1,m,k,j,h,i,a4,a7,b5,!1,a9)
if(a9){A.kd(b1,m,k,!0,h,i,0,a5,b5,!0,!1)
a5=0}}if(a7<=a4){++a6
if(a6>=b0)break}else{a4=a7
a6=0}a3=(a3+1)%b0
a2=b2[a3]
if(!isFinite(a2)||a2<0)a2=0}if(a5>0)A.kd(b1,m,k,!0,h,i,0,a5,b5,!1,!1)}},
bz(a,b,c,d,e,f,g,h,i,j){var s,r,q=f+h,p=g+i,o=q*q+p*p
if(o>1e-12&&j<5){s=1/Math.sqrt(o)
q*=s
p*=s
if(b*(1-(f*q+g*p))>c){r=j+1
A.bz(a,b,c,d,e,f,g,q,p,r)
a.A(d+b*q,e+b*p)
A.bz(a,b,c,d,e,q,p,h,i,r)
return}}if(j===0)a.A(d+b*h,e+b*i)},
m3(a,b,c,d,e,f,g,h,i){A.bz(a,b,c,d,e,f,g,h,i,0)
a.A(d+b*h,e+b*i)},
kw(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a8?-1:1,d=b.length
if(!(a4>=0&&a4<d))return A.a(b,a4)
s=b[a4]*e
r=c.length
if(!(a4<r))return A.a(c,a4)
q=c[a4]*e
if(!(a5>=0&&a5<d))return A.a(b,a5)
p=b[a5]*e
if(!(a5<r))return A.a(c,a5)
o=c[a5]*e
n=-q
m=-o
l=s*p+q*o
k=s*o-q*p
j=a6+a0*n
i=a7+a0*s
h=a6+a0*m
g=a7+a0*p
if(Math.abs(k)<0.0001&&l>0){a.A((j+h)*0.5,(i+g)*0.5)
return}if(k>=0)d=!(k<0.0001&&l<-0.999)
else d=!1
if(d){a.A(j,i)
a.A(a6,a7)
a.A(h,g)
return}if(a3===1){d=1+l
d=d>0.000001&&2<=a1*d}else d=!1
if(d){f=a0/(1+l)
a.A(a6+(n+m)*f,a7+(s+p)*f)}else if(a3===2){a.A(j,i)
if(l<-0.999){A.m3(a,a0,a2,a6,a7,n,s,s,q)
A.m3(a,a0,a2,a6,a7,s,q,m,p)}else A.m3(a,a0,a2,a6,a7,n,s,m,p)}else{a.A(j,i)
a.A(h,g)}},
oa(e6,e7,e8,e9,f0,f1,f2,f3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5
if(e7<=0)return
if(f3.a)s=f3.hw(e6,e7,e8,e9,f0,f1,f2)
else s=!1
if(s)return
r=f0*f0
q=f1>0?f1*0.5:0.12
for(s=e8===2,p=e8===3,o=f3.d,n=f3.e,m=f3.b,l=f3.c,k=e7*0,j=e7*-1,i=0;i<e6.r;++i){h=e6.c
if(!(i<h.length))return A.a(h,i)
g=h[i]
h=e6.d
if(!(i<h.length))return A.a(h,i)
f=h[i]
e=f-g
if(e<=0)continue
h=e6.e
if(!(i<h.length))return A.a(h,i)
d=h[i]===1
c=m.b7(e)
b=l.b7(e)
for(h=e6.a,a=h.length,a0=e6.b,a1=a0.length,a2=c.length,a3=b.length,a4=c.$flags|0,a5=b.$flags|0,a6=g,a7=0;a6<f;++a6){if(!(a6>=0&&a6<a))return A.a(h,a6)
a8=h[a6]
if(!(a6<a1))return A.a(a0,a6)
a9=a0[a6]
if(a7!==0){b0=a7-1
if(!(b0>=0&&b0<a2))return A.a(c,b0)
b1=c[b0]
if(!(b0<a3))return A.a(b,b0)
b0=Math.abs(a8-b1)+Math.abs(a9-b[b0])>=0.000001}else b0=!0
if(b0){a4&2&&A.d(c)
if(!(a7<a2))return A.a(c,a7)
c[a7]=a8
b2=a7+1
a5&2&&A.d(b)
if(!(a7<a3))return A.a(b,a7)
b[a7]=a9
a7=b2}}h=!1
if(d)if(a7>1){if(0>=a2)return A.a(c,0)
h=c[0]
a=a7-1
if(!(a<a2))return A.a(c,a)
a0=c[a]
if(0>=a3)return A.a(b,0)
a1=b[0]
if(!(a<a3))return A.a(b,a)
a=Math.abs(h-a0)+Math.abs(a1-b[a])<0.000001
h=a}if(h)--a7
if(a7===0)continue
if(a7===1){if(0>=a2)return A.a(c,0)
b3=c[0]
if(0>=a3)return A.a(b,0)
b4=b[0]
if(s){f2.ag(!0)
h=b3+e7
f2.A(h,b4)
A.bz(f2,e7,q,b3,b4,1,0,0,-1,0)
a=b3+k
f2.A(a,b4+j)
A.bz(f2,e7,q,b3,b4,0,-1,-1,0,0)
a0=b4+k
f2.A(b3+j,a0)
A.bz(f2,e7,q,b3,b4,-1,0,0,1,0)
f2.A(a,b4+e7)
A.bz(f2,e7,q,b3,b4,0,1,1,0,0)
f2.A(h,a0)
f2.ab()}else if(p){f2.ag(!0)
h=b3-e7
a=b4-e7
f2.A(h,a)
a0=b4+e7
f2.A(h,a0)
h=b3+e7
f2.A(h,a0)
f2.A(h,a)
f2.ab()}continue}b5=d?a7:a7-1
b6=o.b7(b5)
b7=n.b7(b5)
for(h=b6.$flags|0,a=b7.$flags|0,b8=0;b8<b5;b8=b9){b9=b8+1
c0=b9===a7?0:b9
if(!(c0<a2))return A.a(c,c0)
a0=c[c0]
if(!(b8<a2))return A.a(c,b8)
c1=a0-c[b8]
if(!(c0<a3))return A.a(b,c0)
a0=b[c0]
if(!(b8<a3))return A.a(b,b8)
c2=a0-b[b8]
c3=Math.sqrt(c1*c1+c2*c2)
if(c3>1e-9){h&2&&A.d(b6)
if(!(b8<b6.length))return A.a(b6,b8)
b6[b8]=c1/c3
a&2&&A.d(b7)
if(!(b8<b7.length))return A.a(b7,b8)
b7[b8]=c2/c3}else{h&2&&A.d(b6)
if(!(b8<b6.length))return A.a(b6,b8)
b6[b8]=0
a&2&&A.d(b7)
if(!(b8<b7.length))return A.a(b7,b8)
b7[b8]=0}}if(d){f2.ag(!0)
for(c4=b5-1,c5=0;c5<a7;++c5){c6=c5===0?c4:c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kw(f2,b6,b7,e7,r,q,e9,c6,c5,h,b[c5],!1)}f2.ab()
f2.ag(!0)
for(c5=a7-1;c5>=0;--c5){c7=c5===0?c4:c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kw(f2,b6,b7,e7,r,q,e9,c5,c7,h,b[c5],!0)}f2.ab()}else{f2.ag(!0)
if(0>=a2)return A.a(c,0)
h=c[0]
a=b7.length
if(0>=a)return A.a(b7,0)
a0=b7[0]
c8=h+e7*-a0
if(0>=a3)return A.a(b,0)
h=b[0]
a1=b6.length
if(0>=a1)return A.a(b6,0)
a4=e7*b6[0]
c9=h+a4
if(p)f2.A(c8-a4,c9-e7*a0)
else f2.A(c8,c9)
for(h=a7-1,c5=1;c5<h;++c5){if(!(c5<a2))return A.a(c,c5)
a0=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kw(f2,b6,b7,e7,r,q,e9,c5-1,c5,a0,b[c5],!1)}d0=b5-1
if(!(h>=0&&h<a2))return A.a(c,h)
d1=c[h]
if(!(h<a3))return A.a(b,h)
d2=b[h]
if(!(d0>=0&&d0<a1))return A.a(b6,d0)
d3=b6[d0]
if(!(d0<a))return A.a(b7,d0)
d4=b7[d0]
h=-d4
a=e7*h
d5=d1+a
a0=e7*d3
d6=d2+a0
d7=d1-a
d8=d2-a0
if(p){h=e7*d4
f2.A(d5+a0,d6+h)
f2.A(d7+a0,d8+h)}else if(s){f2.A(d5,d6)
A.bz(f2,e7,q,d1,d2,h,d3,d3,d4,0)
h=e7*d4
f2.A(d1+a0,d2+h)
a0=-d3
A.bz(f2,e7,q,d1,d2,d3,d4,d4,a0,0)
f2.A(d1+h,d2+e7*a0)}else{f2.A(d5,d6)
f2.A(d7,d8)}for(c5=a7-2;c5>=1;c5=d9){d9=c5-1
if(!(c5<a2))return A.a(c,c5)
h=c[c5]
if(!(c5<a3))return A.a(b,c5)
A.kw(f2,b6,b7,e7,r,q,e9,c5,d9,h,b[c5],!0)}e0=c[0]
e1=b[0]
e2=b6[0]
e3=b7[0]
h=-e3
a=e7*h
e4=e0-a
a0=e7*e2
e5=e1-a0
if(p)f2.A(e4-a0,e5-e7*e3)
else if(s){f2.A(e4,e5)
a1=-e2
A.bz(f2,e7,q,e0,e1,e3,a1,a1,h,0)
f2.A(e0+e7*a1,e1+a)
A.bz(f2,e7,q,e0,e1,a1,h,h,e2,0)
f2.A(e0+a,e1+a0)}else f2.A(e4,e5)
f2.ab()}}},
ip:function ip(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null},
mT(a,b){var s,r=B.b.bj(1,B.b.gk6(2*b-1)),q=a.length
if(q>=r)s=q>8192&&q>4*r
else s=!0
if(s)return new Int32Array(r)
B.f.aw(a,0,q,0)
return a},
rN(a,b,c,d,e){var s,r,q,p,o
if(a===d||b===d)throw A.b(A.a0("Polygon result must be distinct from the inputs",null))
d.n(0)
if(c===1){d.aF(a,1,0,0,1,0,0)
d.aF(b,1,0,0,1,0,0)
return!0}s=A.nY(a)
r=s==null
if(!r&&!isFinite(s.a[0]))return!1
q=A.nY(b)
p=q==null
if(!p&&!isFinite(q.a[0]))return!1
if(r){if(c===3||c===4||p)return!0
return A.m2(a,b,c,d,e,!1,!1)}if(p){if(c===4)return!0
return A.m2(a,b,c,d,e,!1,!1)}r=s.a
p=r[2]
o=q.a
if((p<o[0]-0.000006||o[2]<r[0]-0.000006||r[3]<o[1]-0.000006||o[3]<r[1]-0.000006)&&c===4)return!0
return A.m2(a,b,c,d,e,!1,!1)},
nY(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
for(s=a1.r,r=a1.a,q=r.length,p=a1.b,o=p.length,n=a1.c,m=n.length,l=a1.d,k=l.length,j=1/0,i=1/0,h=-1/0,g=-1/0,f=0,e=0;e<s;++e){if(!(e<m))return A.a(n,e)
d=n[e]
if(!(e<k))return A.a(l,e)
c=l[e]
if(c-d<3)continue;++f
for(b=d;b<c;++b){if(!(b>=0&&b<q))return A.a(r,b)
a=r[b]
if(!(b<o))return A.a(p,b)
a0=p[b]
if(!isFinite(a)||!isFinite(a0)||Math.abs(a)>1e7||Math.abs(a0)>1e7)return B.bn
if(a<j)j=a
if(a0<i)i=a0
if(a>h)h=a
if(a0>g)g=a0}}if(f===0||!isFinite(j))return null
return new A.cn([j,i,h,g])},
m2(q4,q5,q6,q7,q8,q9,r0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1,o2,o3,o4,o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,q0,q1,q2,q3={}
q3.a=q3.b=0
s=q8.z
B.a.n(s)
r=new A.kq(q3,q8)
if(!r.$2(q4,1)||!r.$2(q5,0))return!1
q=q3.b
if(q===0)return!0
p=q8.a
o=q8.b
if(q<=32)for(q=p.length,n=o.length,m=1;m<q3.b;++m){if(!(m<q))return A.a(p,m)
l=p[m]
if(!(m<n))return A.a(o,m)
k=o[m]
for(j=s.length,i=m;i>0;i=h){h=i-1
if(!(h<j))return A.a(s,h)
g=s[h]
if(!(g<q))return A.a(p,g)
f=B.d.az(p[g],l)
if(f>=0)if(f===0){if(!(g<n))return A.a(o,g)
e=B.d.az(o[g],k)<=0}else e=!1
else e=!0
if(e)break
if(!(i<j))return A.a(s,i)
s[i]=g}B.a.j(s,i,m)}else B.a.bk(s,new A.kr(p,o))
d=q8.Q
c=q8.as
b=!1
if(q6===2)if(q5.r===0){if(q4.r===1){q=q3.b
if(q===q4.f){n=q4.c
if(0>=n.length)return A.a(n,0)
if(n[0]===0){n=q4.d
if(0>=n.length)return A.a(n,0)
q=n[0]===q}else q=b}else q=b}else q=b
b=q}for(q=d.$flags|0,n=d.length,j=c.$flags|0,a=0,a0=0,a1=0;e=q3.b,a1<e;++a1){if(!(a1<s.length))return A.a(s,a1)
m=s[a1]
e=q8.a
if(!(m<e.length))return A.a(e,m)
a2=e[m]
e=q8.b
if(!(m<e.length))return A.a(e,m)
a3=e[m]
e=q8.c
if(!(m<e.length))return A.a(e,m)
a4=e[m]
e=q8.d
if(!(m<e.length))return A.a(e,m)
a5=e[m]
e=q8.e
if(!(m<e.length))return A.a(e,m)
a6=e[m]
e=q8.f
if(!(m<e.length))return A.a(e,m)
a7=e[m]
a8=a4-a2
a9=a5-a3
b0=a8*a8+a9*a9
if(b&&b0<=36000000000000005e-27)b=!1
b1=1/Math.sqrt(b0)
j&2&&A.d(c)
e=c.length
if(!(m<e))return A.a(c,m)
c[m]=b1
b2=B.d.L(0.0000025*b1,1e-12,0.49)
for(b3=0.000006*b1,b4=a6-0.000006,b5=a2-0.000006,b6=1/b0,b7=1-b2,b8=1+b3,b9=-b3,c0=0,c1=0;c1<a;++c1){if(!(c1<n))return A.a(d,c1)
i=d[c1]
c2=q8.c
if(!(i>=0&&i<c2.length))return A.a(c2,i)
c3=c2[i]
if(c3<b5)continue
c4=c0+1
q&2&&A.d(d)
if(!(c0<n))return A.a(d,c0)
d[c0]=i
c2=q8.f
if(!(i<c2.length))return A.a(c2,i)
c5=c2[i]
c2=q8.e
if(!(i<c2.length))return A.a(c2,i)
c6=c2[i]
if(c5<b4||a7<c6-0.000006){c0=c4
continue}c2=q8.a
if(!(i<c2.length))return A.a(c2,i)
c7=c2[i]
c2=q8.b
if(!(i<c2.length))return A.a(c2,i)
c8=c2[i]
c2=q8.d
if(!(i<c2.length))return A.a(c2,i)
c9=c2[i]
d0=c3-c7
d1=c9-c8
if(!(i<e))return A.a(c,i)
d2=c[i]
d3=B.d.L(0.0000025*d2,1e-12,0.49)
d4=a8*d1-a9*d0
d5=d4*b1*d2
if(b){d6=Math.abs(m-i)
c2=d6!==1&&d6!==q3.b-1||Math.abs(d5)<=0.00000101
b=!c2}c2=Math.abs(d5)
if(c2<=0.000001){d7=c7-a2
d8=c8-a3
d9=Math.abs(d7*a9-d8*a8)*b1
e0=c3-a2
e1=c9-a3
e2=Math.abs(e0*a9-e1*a8)*b1
e3=a2-c7
e4=a3-c8
e5=Math.abs(e3*d1-e4*d0)*d2
e6=a4-c7
e7=a5-c8
e8=Math.abs(e6*d1-e7*d0)*d2
e9=d9<=0.000006
if(e9||e2<=0.000006||e5<=0.000006||e8<=0.000006){f0=1/(d0*d0+d1*d1)
if(e9){f1=(d7*a8+d8*a9)*b6
if(f1>b2&&f1<b7){++a0
if(a0>32768)return!1
q8.bn(m,f1)}}if(e2<=0.000006){f1=(e0*a8+e1*a9)*b6
if(f1>b2&&f1<b7){++a0
if(a0>32768)return!1
q8.bn(m,f1)}}if(e5<=0.000006){f2=(e3*d0+e4*d1)*f0
if(f2>d3&&f2<1-d3){++a0
if(a0>32768)return!1
q8.bn(i,f2)}}if(e8<=0.000006){f2=(e6*d0+e7*d1)*f0
if(f2>d3&&f2<1-d3){++a0
if(a0>32768)return!1
q8.bn(i,f2)}}}if(!(d9<=0.0000025&&e2<=0.0000025))f3=e5<=0.0000025&&e8<=0.0000025
else f3=!0
if(f3||c2<=1e-13){c0=c4
continue}}c2=!0
if(!(a2===c7&&a3===c8))if(!(a4===c3&&a5===c9))if(!(a2===c3&&a3===c9))c2=a4===c7&&a5===c8
if(c2){c0=c4
continue}f4=c7-a2
f5=c8-a3
f6=1/d4
f1=(f4*d1-f5*d0)*f6
f2=(f4*a9-f5*a8)*f6
f7=0.000006*d2
if(f1>=b9&&f1<=b8&&f2>=-f7&&f2<=1+f7){f8=B.d.L(f1,0,1)
f9=B.d.L(f2,0,1)
c2=a2+f8*a8-(c7+f9*d0)
d7=a3+f8*a9-(c8+f9*d1)
if(c2*c2+d7*d7<=14400000000000002e-26){if(f8>b2&&f8<b7){++a0
if(a0>32768)return!1
q8.bn(m,f8)}if(f9>d3&&f9<1-d3){++a0
if(a0>32768)return!1
q8.bn(i,f9)}}}c0=c4}q&2&&A.d(d)
if(!(c0<n))return A.a(d,c0)
d[c0]=m
a=c0+1}if(b&&a0===0){l=q4.a
k=q4.b
for(s=l.length,q=k.length,g0=0,m=1;m<e;++m){if(!(m<s))return A.a(l,m)
n=l[m]
if(!(g0>=0&&g0<s))return A.a(l,g0)
j=l[g0]
if(!(n<j))if(n===j){if(!(m<q))return A.a(k,m)
n=k[m]
if(!(g0<q))return A.a(k,g0)
n=n<k[g0]}else n=!1
else n=!0
if(n)g0=m}g=g0===0?e-1:g0-1
g1=g0+1
if(g1===e)g1=0
if(!(g0>=0&&g0<s))return A.a(l,g0)
n=l[g0]
if(!(g>=0&&g<s))return A.a(l,g)
j=l[g]
if(!(g1>=0&&g1<q))return A.a(k,g1)
e=k[g1]
if(!(g0<q))return A.a(k,g0)
b4=k[g0]
if(!(g<q))return A.a(k,g)
b5=k[g]
if(!(g1<s))return A.a(l,g1)
b7=l[g1]
q7.ag(!0)
if(0>=s)return A.a(l,0)
b8=l[0]
if(0>=q)return A.a(k,0)
q7.A(b8,k[0])
for(n=(n-j)*(e-b4)-(b4-b5)*(b7-n)>0,m=1;j=q3.b,m<j;++m){i=n?m:j-m
if(!(i>=0&&i<s))return A.a(l,i)
j=l[i]
if(!(i<q))return A.a(k,i)
q7.A(j,k[i])}q7.ab()
return!0}q3.c=0
q8.CW=A.mT(q8.CW,2*e+a0)
q8.cy=A.mT(q8.cy,e+a0)
s=q8.cx
q=q8.CW
n=q.length
j=n/2|0
if(s.length!==j)s=q8.cx=new Int32Array(j)
g2=new A.kt(q3,n-1,q,s,q8)
g3=q8.db
B.a.n(g3)
g4=q8.dx
B.a.n(g4)
g5=q8.dy
B.a.n(g5)
g6=q8.fr
B.a.n(g6)
g7=q8.cy
for(j=q8.at,m=0;m<q3.b;++m){e=q8.a
if(!(m<e.length))return A.a(e,m)
g8=e[m]
e=q8.b
if(!(m<e.length))return A.a(e,m)
g9=e[m]
e=q8.c
if(!(m<e.length))return A.a(e,m)
h0=e[m]
e=q8.d
if(!(m<e.length))return A.a(e,m)
h1=e[m]
e=q8.x
if(!(m<e.length))return A.a(e,m)
h2=e[m]
e=q8.r
if(!(m<e.length))return A.a(e,m)
h3=e[m]
e=q8.w
if(!(m<e.length))return A.a(e,m)
h4=e[m]
e=h2===1
h5=e?h3:h4
h6=e?h4:h3
b4=q8.y
if(!(m<b4.length))return A.a(b4,m)
h7=b4[m]!==0
if(!(m<j.length))return A.a(j,m)
h8=j[m]
h9=g2.$3(g8,g9,h5)
if(h8!=null&&h8.length!==0){B.a.d_(h8)
for(b4=h0-g8,b5=h1-g9,i0=0,i1=0;i1<h8.length;++i1){f1=h8[i1]
if(f1-i0<=1e-9||1-f1<=1e-9)continue
i2=e?f1:1-f1
i3=g2.$3(g8+b4*f1,g9+b5*f1,h3+i2)
if(i3!==h9){b7=q8.ax
b8=q8.ay
b9=h7?h2:0
if(!A.nE(h9,i3,b9,h7?0:h2,b7,b8,g3,g4,g5,g6,g7))return!1
i0=f1
h9=i3}}}i4=g2.$3(h0,h1,h6)
if(i4!==h9){e=q8.ax
b4=q8.ay
b5=h7?h2:0
if(!A.nE(h9,i4,b5,h7?0:h2,e,b4,g3,g4,g5,g6,g7))return!1}}i5=q8.ax
i6=q8.ay
i7=q8.ch
i8=g3.length
if(i8===0)return!0
i9=q8.fx
B.a.n(i9)
j0=q8.fy
B.a.n(j0)
j1=q8.go
B.a.n(j1)
j2=q8.id
B.a.n(j2)
for(j=i6.length,e=i5.length,j3=0;j3<i8;++j3){if(!(j3<g5.length))return A.a(g5,j3)
if(g5[j3]===0){if(!(j3<g6.length))return A.a(g6,j3)
b4=g6[j3]===0}else b4=!1
if(b4)continue
if(!(j3<g3.length))return A.a(g3,j3)
f2=g3[j3]
if(!(j3<g4.length))return A.a(g4,j3)
j4=g4[j3]
if(!(j4>=0&&j4<e))return A.a(i5,j4)
b4=i5[j4]
if(!(f2>=0&&f2<e))return A.a(i5,f2)
j5=b4-i5[f2]
if(!(j4<j))return A.a(i6,j4)
b4=i6[j4]
if(!(f2<j))return A.a(i6,f2)
if(j5>=Math.abs(b4-i6[f2]))B.a.k(j1,j3)
else B.a.k(j2,j3)
if(j5>0)B.a.k(i9,j3)
if(i6[f2]!==i6[j4])B.a.k(j0,j3)}if(j1.length===0&&j2.length===0)return!0
j6=q8.e
j6=i8<=j6.length?j6:J.oQ(B.f.gb6(q))
if(j1.length!==0){for(b4=i9.length,b5=g3.length,b7=j6.$flags|0,j7=0;j7<b4;++j7){j3=i9[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b8=g3[j3]
if(!(b8>=0&&b8<e))return A.a(i5,b8)
b8=i5[b8]
b7&2&&A.d(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=b8}A.ku(i9,j6,g7,!1)
for(b4=j1.length,b5=g3.length,b8=g4.length,j7=0;j7<b4;++j7){j3=j1[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b9=g3[j3]
if(!(b9>=0&&b9<e))return A.a(i5,b9)
b9=i5[b9]
if(!(j3<b8))return A.a(g4,j3)
c2=g4[j3]
if(!(c2>=0&&c2<e))return A.a(i5,c2)
c2=i5[c2]
b7&2&&A.d(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=b9+c2}A.ku(j1,j6,g7,!0)}if(j2.length!==0){for(b4=j0.length,b5=g3.length,b7=g4.length,b8=j6.$flags|0,j7=0;j7<b4;++j7){j3=j0[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b9=g3[j3]
if(!(b9>=0&&b9<j))return A.a(i6,b9)
b9=i6[b9]
if(!(j3<b7))return A.a(g4,j3)
c2=g4[j3]
if(!(c2>=0&&c2<j))return A.a(i6,c2)
c2=Math.min(b9,i6[c2])
b8&2&&A.d(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=c2}A.ku(j0,j6,g7,!1)
for(b4=j2.length,b5=g3.length,b7=g4.length,j7=0;j7<b4;++j7){j3=j2[j7]
if(!(j3>=0&&j3<b5))return A.a(g3,j3)
b9=g3[j3]
if(!(b9>=0&&b9<j))return A.a(i6,b9)
b9=i6[b9]
if(!(j3<b7))return A.a(g4,j3)
c2=g4[j3]
if(!(c2>=0&&c2<j))return A.a(i6,c2)
c2=i6[c2]
b8&2&&A.d(j6)
if(!(j3<j6.length))return A.a(j6,j3)
j6[j3]=b9+c2}A.ku(j2,j6,g7,!0)}b4=g7.length
j8=b4>>>1
j9=n>>>1
q3.d=0
k0=new A.kp(q3,g7,j8,q,j9)
k1=i9.length
for(b5=s.$flags|0,b7=s.length,k2=0,k3=0,a1=0;a1<j1.length;++a1,k2=c0){j3=j1[a1]
b8=g3.length
if(!(j3>=0&&j3<b8))return A.a(g3,j3)
f2=g3[j3]
b9=g4.length
if(!(j3<b9))return A.a(g4,j3)
j4=g4[j3]
if(!(f2>=0&&f2<e))return A.a(i5,f2)
k4=i5[f2]
if(!(j4>=0&&j4<e))return A.a(i5,j4)
f4=i5[j4]
if(!(f2<j))return A.a(i6,f2)
k5=i6[f2]
if(!(j4<j))return A.a(i6,j4)
k6=0.5*(k4+f4)
k7=0.5*(k5+i6[j4])
for(c2=i9.length;k3<k1;k2=k9){if(!(k3>=0&&k3<c2))return A.a(i9,k3)
k8=i9[k3]
if(!(k8>=0&&k8<b8))return A.a(g3,k8)
d7=g3[k8]
if(!(d7>=0&&d7<e))return A.a(i5,d7)
if(i5[d7]>k6)break
k9=k2+1
b5&2&&A.d(s)
if(!(k2>=0&&k2<b7))return A.a(s,k2)
s[k2]=k8;++k3}for(c2=g5.length,d7=g6.length,l0=0,l1=0,c0=0,c1=0;c1<k2;++c1){if(!(c1<b7))return A.a(s,c1)
l2=s[c1]
if(!(l2>=0&&l2<b8))return A.a(g3,l2)
d8=g3[l2]
if(!(d8>=0&&d8<e))return A.a(i5,d8)
l3=i5[d8]
if(!(l2<b9))return A.a(g4,l2)
e0=g4[l2]
if(!(e0>=0&&e0<e))return A.a(i5,e0)
l4=i5[e0]
if(l4<=k6)continue
c4=c0+1
b5&2&&A.d(s)
if(!(c0<b7))return A.a(s,c0)
s[c0]=l2
if(l2===j3){c0=c4
continue}if(!(d8<j))return A.a(i6,d8)
l5=i6[d8]
if(!(e0<j))return A.a(i6,e0)
if((k6-l3)*(i6[e0]-l5)<(k7-l5)*(l4-l3)){if(!(l2<c2))return A.a(g5,l2)
l0+=g5[l2]
if(!(l2<d7))return A.a(g6,l2)
l1+=g6[l2]}c0=c4}if(!(j3<c2))return A.a(g5,j3)
b8=g5[j3]
if(!(j3<d7))return A.a(g6,j3)
d7=g6[j3]
l6=A.kc(l0!==0,l1!==0,q6)
l7=A.kc(l0+b8!==0,l1+d7!==0,q6)
if(l6===l7)continue
if(l7)k0.$2(f2,j4)
else k0.$2(j4,f2)}l8=j0.length
for(k2=0,l9=0,a1=0;a1<j2.length;++a1,k2=c0){j3=j2[a1]
b8=g3.length
if(!(j3>=0&&j3<b8))return A.a(g3,j3)
f2=g3[j3]
b9=g4.length
if(!(j3<b9))return A.a(g4,j3)
j4=g4[j3]
if(!(f2>=0&&f2<e))return A.a(i5,f2)
k4=i5[f2]
if(!(j4>=0&&j4<e))return A.a(i5,j4)
f4=i5[j4]
if(!(f2<j))return A.a(i6,f2)
k5=i6[f2]
if(!(j4<j))return A.a(i6,j4)
f5=i6[j4]
k6=0.5*(k4+f4)
k7=0.5*(k5+f5)
for(c2=j0.length;l9<l8;k2=k9){if(!(l9>=0&&l9<c2))return A.a(j0,l9)
k8=j0[l9]
if(!(k8>=0&&k8<b8))return A.a(g3,k8)
m0=g3[k8]
if(!(k8<b9))return A.a(g4,k8)
m1=g4[k8]
if(!(m0>=0&&m0<j))return A.a(i6,m0)
d7=i6[m0]
if(!(m1>=0&&m1<j))return A.a(i6,m1)
if(Math.min(d7,i6[m1])>k7)break
k9=k2+1
b5&2&&A.d(s)
if(!(k2>=0&&k2<b7))return A.a(s,k2)
s[k2]=k8;++l9}for(c2=g5.length,d7=g6.length,m2=0,m3=0,c0=0,c1=0;c1<k2;++c1){if(!(c1<b7))return A.a(s,c1)
l2=s[c1]
if(!(l2>=0&&l2<b8))return A.a(g3,l2)
m4=g3[l2]
if(!(l2<b9))return A.a(g4,l2)
m5=g4[l2]
if(!(m4>=0&&m4<j))return A.a(i6,m4)
l5=i6[m4]
if(!(m5>=0&&m5<j))return A.a(i6,m5)
m6=i6[m5]
if((l5>m6?l5:m6)<=k7)continue
c4=c0+1
b5&2&&A.d(s)
if(!(c0<b7))return A.a(s,c0)
s[c0]=l2
if(l2===j3){c0=c4
continue}if(!(m4<e))return A.a(i5,m4)
l3=i5[m4]
if(!(m5<e))return A.a(i5,m5)
l4=i5[m5]
m7=l5<m6?1:-1
m8=(k7-l5)*(l4-l3)
m9=(k6-l3)*(m6-l5)
if(m7===1?m8<m9:m8>m9){if(!(l2<c2))return A.a(g5,l2)
m2-=g5[l2]*m7
if(!(l2<d7))return A.a(g6,l2)
m3-=g6[l2]*m7}c0=c4}n0=k5<f5?1:-1
if(!(j3<c2))return A.a(g5,j3)
b8=g5[j3]
if(!(j3<d7))return A.a(g6,j3)
d7=g6[j3]
n1=A.kc(m2!==0,m3!==0,q6)
if(n1===A.kc(m2-b8*n0!==0,m3-d7*n0!==0,q6))continue
if(n1===(n0===1))k0.$2(f2,j4)
else k0.$2(j4,f2)}B.f.aw(q,0,q3.c,-1)
for(m=q3.d-1,b8=g7.$flags|0,b9=q.$flags|0;m>=0;--m){c2=j8+m
if(!(c2<b4))return A.a(g7,c2)
f2=g7[c2]
if(!(f2>=0&&f2<n))return A.a(q,f2)
c2=q[f2]
b8&2&&A.d(g7)
if(!(m<b4))return A.a(g7,m)
g7[m]=c2
b9&2&&A.d(q)
q[f2]=m}n2=q8.k1
B.a.n(n2)
n3=q8.k2
B.a.n(n3)
n4=q8.k3
B.a.n(n4)
n5=q8.k4
B.a.n(n5)
n6=q8.ok
B.a.n(n6)
n7=q8.p1
B.a.n(n7)
n8=q8.p2
B.a.n(n8)
for(b9=i7.length,n9=0,o0=0;c2=q3.d,o0<c2;++o0){d7=j8+o0
if(!(d7<b4))return A.a(g7,d7)
o1=g7[d7]
if(o1<0)continue
o2=c2+1
for(o3=o0,o4=n9;o5=o2-1,o6=!1,o2>0;o2=o5,o3=o8,o4=o7){c2=j8+o3
if(!(c2>=0&&c2<b4))return A.a(g7,c2)
f2=g7[c2]
d7=j9+o3
if(!(d7>=0&&d7<n))return A.a(q,d7)
j4=q[d7]
b8&2&&A.d(g7)
g7[c2]=-1
o7=o4+1
b5&2&&A.d(s)
if(!(o4>=0&&o4<b7))return A.a(s,o4)
s[o4]=f2
if(j4===o1){o4=o7
o6=!0
break}if(!(j4>=0&&j4<n))return A.a(q,j4)
k8=q[j4]
o8=-1
o9=0
while(k8!==-1){c2=j8+k8
if(!(c2>=0&&c2<b4))return A.a(g7,c2)
if(g7[c2]>=0){++o9
o8=k8}if(!(k8>=0&&k8<b4))return A.a(g7,k8)
k8=g7[k8]}if(o9===0){o4=o7
break}if(o9>1){if(!(f2>=0&&f2<j))return A.a(i6,f2)
c2=i6[f2]
if(!(j4<j))return A.a(i6,j4)
d7=i6[j4]
if(!(f2<e))return A.a(i5,f2)
d8=i5[f2]
if(!(j4<e))return A.a(i5,j4)
p0=Math.atan2(c2-d7,d8-i5[j4])
k8=q[j4]
p1=1/0
while(k8!==-1){A:{c2=j8+k8
if(!(c2>=0&&c2<b4))return A.a(g7,c2)
if(g7[c2]<0)break A
c2=j9+k8
if(!(c2>=0&&c2<n))return A.a(q,c2)
p2=q[c2]
if(!(p2>=0&&p2<j))return A.a(i6,p2)
c2=i6[p2]
d7=i6[j4]
if(!(p2<e))return A.a(i5,p2)
p3=p0-Math.atan2(c2-d7,i5[p2]-i5[j4])
while(p3<=0)p3+=6.283185307179586
if(p3<p1){p1=p3
o8=k8}}if(!(k8>=0&&k8<b4))return A.a(g7,k8)
k8=g7[k8]}}}if(!o6||o4-n9<3){q7.x=q7.w=q7.r=q7.f=0
return q7.y=!1}p4=o4-n9
if(!(n9>=0&&n9<b7))return A.a(s,n9)
c2=s[n9]
if(!(c2>=0&&c2<b9))return A.a(i7,c2)
p5=i7[c2]
if(!(c2<e))return A.a(i5,c2)
p6=i5[c2]
if(!(c2<j))return A.a(i6,c2)
p7=i6[c2]
for(p8=0,m=1;m<p4;++m){c2=n9+m
if(!(c2<b7))return A.a(s,c2)
p9=s[c2]
if(!(p9>=0&&p9<b9))return A.a(i7,p9)
q0=i7[p9]
if(!(p9<e))return A.a(i5,p9)
l=i5[p9]
if(!(p9<j))return A.a(i6,p9)
k=i6[p9]
c2=!0
if(!(q0<p5))if(q0===p5){if(!(k<p7))c2=k===p7&&l<p6}else c2=!1
if(c2){p7=k
p6=l
p5=q0
p8=m}}B.a.k(n8,n8.length)
B.a.k(n2,n9)
B.a.k(n3,o4)
B.a.k(n4,p8)
B.a.k(n5,p5)
B.a.k(n6,p6)
B.a.k(n7,p7)
n9=o4}B.a.bk(n8,new A.ks(n5,n7,n6))
for(q1=0;q1<n8.length;++q1){q2=n8[q1]
if(!(q2<n2.length))return A.a(n2,q2)
q=n2[q2]
if(!(q2<n3.length))return A.a(n3,q2)
n=n3[q2]
if(!(q2<n4.length))return A.a(n4,q2)
A.qU(s,q,n,n4[q2],i5,i6,q7)}return!0},
ku(a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=a7.length
if(b0&&a6>32)for(s=a9.$flags|0,r=0;r<a6;++r){q=a6+r
p=a7[r]
s&2&&A.d(a9)
if(!(q<a9.length))return A.a(a9,q)
a9[q]=p}for(s=a8.length,o=0;o<a6;o=n){n=o+16
m=Math.min(n,a6)
for(r=o+1;r<m;++r){if(!(r<a6))return A.a(a7,r)
l=a7[r]
if(!(l>=0&&l<s))return A.a(a8,l)
k=a8[l]
q=k===0
p=1/k<0
j=r
for(;;){i=!1
if(j>o){h=j-1
if(!(h<a6))return A.a(a7,h)
h=a7[h]
if(!(h>=0&&h<s))return A.a(a8,h)
h=a8[h]
if(!(h>k)){if(h===0)if(q)if(p)i=!(1/h<0)}else i=!0}if(!i)break
g=j-1
if(!(g>=0&&g<a6))return A.a(a7,g)
i=a7[g]
if(!(j>=0&&j<a6))return A.a(a7,j)
a7[j]=i
j=g}if(!(j>=0&&j<a6))return A.a(a7,j)
a7[j]=l}}for(q=a9.length,p=a9.$flags|0,f=16;f<a6;f*=2)for(i=2*f,o=0;e=o+f,e<a6;o+=i){h=e-1
d=a7.length
if(!(h>=0&&h<d))return A.a(a7,h)
h=a7[h]
if(!(h>=0&&h<s))return A.a(a8,h)
h=a8[h]
if(!(e>=0&&e<d))return A.a(a7,e)
c=a7[e]
if(!(c>=0&&c<s))return A.a(a8,c)
c=a8[c]
if(!(h>c)){b=!1
if(h===0)if(c===0)if(1/c<0)h=!(1/h<0)
else h=b
else h=b
else h=b}else h=!0
if(!h)continue
m=Math.min(e+f,a6)
for(r=o;r<e;++r){if(!(r<d))return A.a(a7,r)
h=a7[r]
p&2&&A.d(a9)
if(!(r<q))return A.a(a9,r)
a9[r]=h}a=o
a0=e
a1=a
for(;;){if(!(a1<e&&a0<m))break
if(!(a1<q))return A.a(a9,a1)
h=a9[a1]
if(!(h>=0&&h<s))return A.a(a8,h)
d=a8[h]
c=a7.length
if(!(a0<c))return A.a(a7,a0)
b=a7[a0]
if(!(b>=0&&b<s))return A.a(a8,b)
a2=a8[b]
if(!(d>a2)){a3=!1
if(d===0)if(a2===0)if(1/a2<0)d=!(1/d<0)
else d=a3
else d=a3
else d=a3}else d=!0
a4=a+1
if(d){++a0
if(!(a<c))return A.a(a7,a)
a7[a]=b}else{++a1
B.a.j(a7,a,h)}a=a4}for(;a1<e;a=a4,a1=a5){a4=a+1
a5=a1+1
if(!(a1<q))return A.a(a9,a1)
B.a.j(a7,a,a9[a1])}}if(b0&&a6>32)for(p=a7.length,r=1;r<a6;++r){if(!(r<p))return A.a(a7,r)
i=a7[r]
if(!(i>=0&&i<s))return A.a(a8,i)
i=a8[i]
h=r-1
if(!(h<p))return A.a(a7,h)
h=a7[h]
if(!(h>=0&&h<s))return A.a(a8,h)
if(i===a8[h]){for(j=0;j<a6;++j){s=a6+j
if(!(s<q))return A.a(a9,s)
B.a.j(a7,j,a9[s])}B.a.bk(a7,new A.kv(a8))
break}}},
kc(a,b,c){var s
switch(c){case 2:s=a||b
break
case 3:s=a&&!b
break
case 4:s=a&&b
break
case 5:s=a!==b
break
default:s=a||b
break}return s},
ro(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
lT(a,b){var s=a^B.b.P(a,4294967296)
return(s&65535)*b+(((s>>>16)*b&65535)<<16>>>0)>>>0&2147483647},
nE(a,b,c,a0,a1,a2,a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=a1.length
if(!(a>=0&&a<d))return A.a(a1,a)
s=a1[a]
r=a2.length
if(!(a<r))return A.a(a2,a)
q=a2[a]
if(!(b>=0&&b<d))return A.a(a1,b)
p=a1[b]
if(!(b<r))return A.a(a2,b)
o=a2[b]
if(!(s<p))d=s===p&&q<o
else d=!0
if(d){n=a0
m=c
l=b
k=a}else{m=-c
n=-a0
l=a
k=b}d=a7.length
j=d-1
i=k*73856093^l*19349663
h=((i^i>>>16)&j)>>>0
r=a3.length
g=a4.length
for(;;){if(!(h>=0&&h<d))return A.a(a7,h)
f=a7[h]
if(!(f!==0))break
e=f-1
if(!(e>=0&&e<r))return A.a(a3,e)
if(a3[e]===k){if(!(e<g))return A.a(a4,e)
f=a4[e]===l}else f=!1
if(f){if(!(e<a5.length))return A.a(a5,e)
B.a.j(a5,e,a5[e]+m)
if(!(e<a6.length))return A.a(a6,e)
B.a.j(a6,e,a6[e]+n)
return!0}h=(h+1&j)>>>0}if(r>=32768)return!1
B.a.k(a3,k)
B.a.k(a4,l)
B.a.k(a5,m)
B.a.k(a6,n)
a7.$flags&2&&A.d(a7)
a7[h]=r+1
return!0},
qU(a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=a5-a4
a9.ag(!0)
s=a4+a6
for(r=a3.length,q=a7.length,p=a8.length,o=0,n=0,m=0,l=0;l<a2;++l){if(!(s<r))return A.a(a3,s)
k=a3[s]
if(!(k>=0&&k<q))return A.a(a7,k)
j=a7[k]
if(!(k<p))return A.a(a8,k)
i=a8[k];++s
if(s===a5)s=a4
if(!(s<r))return A.a(a3,s)
h=a3[s]
if(!(h>=0&&h<q))return A.a(a7,h)
g=a7[h]
if(!(h<p))return A.a(a8,h)
f=a8[h]
if(m>0){e=j-o
d=i-n
c=g-j
b=f-i
a=Math.sqrt(e*e+d*d)
a0=Math.sqrt(c*c+b*b)
if(a>0&&a0>0){a1=a*a0
if((e*c+d*b)/a1>0.999999&&Math.abs(e*b-d*c)/a1<=0.000001)continue}}a9.A(j,i);++m
n=i
o=j}a9.ab()},
i3:function i3(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=a3
_.fr=a4
_.fx=a5
_.fy=a6
_.go=a7
_.id=a8
_.k1=a9
_.k2=b0
_.k3=b1
_.k4=b2
_.ok=b3
_.p1=b4
_.p2=b5},
kq:function kq(a,b){this.a=a
this.b=b},
kr:function kr(a,b){this.a=a
this.b=b},
kt:function kt(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
kp:function kp(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ks:function ks(a,b,c){this.a=a
this.b=b
this.c=c},
kv:function kv(a){this.a=a},
cd(a,b){var s=new Float32Array(b),r=new Float32Array(b),q=new Int32Array(a),p=new Int32Array(a)
return new A.b6(s,r,q,p,new Uint8Array(a))},
px(a,b,c,d,e,f,g,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h=f-3
for(s=a.length,r=c.$flags|0,q=b.length,p=d.$flags|0,o=g,n=e;n<h;){if(!(n>=0&&n<s))return A.a(a,n)
m=a[n]
r&2&&A.d(c)
l=c.length
if(!(o>=0&&o<l))return A.a(c,o)
c[o]=a0*m+a2
if(!(n<q))return A.a(b,n)
m=b[n]
p&2&&A.d(d)
k=d.length
if(!(o<k))return A.a(d,o)
d[o]=a1*m+a3
m=o+1
j=n+1
if(!(j<s))return A.a(a,j)
i=a[j]
if(!(m<l))return A.a(c,m)
c[m]=a0*i+a2
if(!(j<q))return A.a(b,j)
j=b[j]
if(!(m<k))return A.a(d,m)
d[m]=a1*j+a3
j=o+2
m=n+2
if(!(m<s))return A.a(a,m)
i=a[m]
if(!(j<l))return A.a(c,j)
c[j]=a0*i+a2
if(!(m<q))return A.a(b,m)
m=b[m]
if(!(j<k))return A.a(d,j)
d[j]=a1*m+a3
m=o+3
j=n+3
if(!(j<s))return A.a(a,j)
i=a[j]
if(!(m<l))return A.a(c,m)
c[m]=a0*i+a2
if(!(j<q))return A.a(b,j)
j=b[j]
if(!(m<k))return A.a(d,m)
d[m]=a1*j+a3
n+=4
o+=4}while(n<f){if(!(n>=0&&n<s))return A.a(a,n)
m=a[n]
r&2&&A.d(c)
if(!(o>=0&&o<c.length))return A.a(c,o)
c[o]=a0*m+a2
if(!(n<q))return A.a(b,n)
m=b[n]
p&2&&A.d(d)
if(!(o<d.length))return A.a(d,o)
d[o]=a1*m+a3;++n;++o}},
pw(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a6-3
for(s=a1.length,r=a2.length,q=a3.$flags|0,p=a4.$flags|0,o=a7,n=a5;n<a0;){if(!(n>=0&&n<s))return A.a(a1,n)
m=a1[n]
if(!(n<r))return A.a(a2,n)
l=a2[n]
k=n+1
if(!(k<s))return A.a(a1,k)
j=a1[k]
if(!(k<r))return A.a(a2,k)
i=a2[k]
k=n+2
if(!(k<s))return A.a(a1,k)
h=a1[k]
if(!(k<r))return A.a(a2,k)
g=a2[k]
k=n+3
if(!(k<s))return A.a(a1,k)
f=a1[k]
if(!(k<r))return A.a(a2,k)
e=a2[k]
q&2&&A.d(a3)
k=a3.length
if(!(o>=0&&o<k))return A.a(a3,o)
a3[o]=a8*m+b0*l+b2
p&2&&A.d(a4)
d=a4.length
if(!(o<d))return A.a(a4,o)
a4[o]=a9*m+b1*l+b3
c=o+1
if(!(c<k))return A.a(a3,c)
a3[c]=a8*j+b0*i+b2
if(!(c<d))return A.a(a4,c)
a4[c]=a9*j+b1*i+b3
c=o+2
if(!(c<k))return A.a(a3,c)
a3[c]=a8*h+b0*g+b2
if(!(c<d))return A.a(a4,c)
a4[c]=a9*h+b1*g+b3
c=o+3
if(!(c<k))return A.a(a3,c)
a3[c]=a8*f+b0*e+b2
if(!(c<d))return A.a(a4,c)
a4[c]=a9*f+b1*e+b3
n+=4
o+=4}while(n<a6){if(!(n>=0&&n<s))return A.a(a1,n)
b=a1[n]
if(!(n<r))return A.a(a2,n)
a=a2[n]
q&2&&A.d(a3)
if(!(o>=0&&o<a3.length))return A.a(a3,o)
a3[o]=a8*b+b0*a+b2
p&2&&A.d(a4)
if(!(o<a4.length))return A.a(a4,o)
a4[o]=a9*b+b1*a+b3;++n;++o}},
bE:function bE(a){this.a=a},
b6:function b6(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.x=_.w=_.r=_.f=0
_.y=!1},
qP(a,b){var s,r,q
if(b<=0)return
if(b<=16384){B.k.v(a,0,b,$.mr())
return}for(s=0;s<b;s=r){r=s+16384
q=r<b?r:b
B.k.v(a,s,q,$.mr())}},
t5(a){var s=$.q
if(s!=null)return A.lm(null,t.H)
s=$.m6
return s==null?$.m6=A.kh(a).hO(new A.kJ()):s},
kh(a){var s=0,r=A.ki(t.H),q,p,o,n,m
var $async$kh=A.kx(function(b,c){if(b===1)return A.k6(c,r)
for(;;)switch(s){case 0:n=A
m=A
s=2
return A.cZ(A.ht(A.G(v.G.WebAssembly.instantiate(a)),t.m),$async$kh)
case 2:o=n.G(m.G(c.instance).exports)
for(q=0;q<16;++q){p=B.aI[q]
if(!(typeof o[p]==="function"))throw A.b(A.as("Missing FastLottie Wasm function: "+p))}o._initialize()
if(t.a.a(A.G(o.memory).buffer).byteLength===0)throw A.b(A.as("FastLottie Wasm memory is empty"))
$.q=o
return A.k7(null,r)}})
return A.k8($async$kh,r)},
c0(a){var s,r,q=$.q
q.toString
s=a===0?1:a
r=A.j(q.malloc(s))>>>0
if(r===0)throw A.b(A.as("Could not allocate "+a+" Wasm bytes"))
B.o.aw(A.lA(t.a.a(A.G($.q.memory).buffer),r,a),0,a,0)
return r},
hZ(a){var s=new A.bq(!0,a,null,null),r=$.q!=null
if(r)s.c=A.c0(a*4)
else s.d=new Uint32Array(a)
return s},
cv(a,b){var s
if(b<=0)return
s=a.b
if(b>s)throw A.b(A.ac(b,0,s,"count",null))
s=a.c
if(s!=null){$.ae=$.ae+1
$.q.fastlottie_clear_pixels(s,b)}else A.qP(a.gt(),b)},
tk(a,b,c,d,e,f,g){var s,r,q,p=a.c
if(p!=null&&e.b!=null&&d>0&&f>=0&&f*2<=e.a){if(f===0)return!0
$.ae=$.ae+1
s=$.q
s.toString
r=a.b
q=e.b
q.toString
A.cs(s,"fastlottie_fill_solid_spans_v2",[p,r,b,c,d,q,f,g],t.H)
return!0}return!1},
og(a,b,c,d,e,f,g){var s,r=a.c,q=d.c
if(r==null||q==null||e<=0||f<=0||c<=0||b<0||d.b<e*f||b+(f-1)*c+e>a.b)return!1
$.ae=$.ae+1
s=$.q
s.toString
A.cs(s,"fastlottie_blend_rect",[r,b,c,q,e,f,g],t.H)
return!0},
tb(a,b,c,d,e,f,g,h){if(h>=255)return A.og(a,b,c,d,e,f,g)
return!1},
tc(a,b,c,d,e,f,g,h){var s,r=a.c,q=e.b
if(r==null||q==null||d<=0||f<0||f*2>e.a)return!1
if(f===0)return!0
$.ae=$.ae+1
s=$.q
s.toString
A.cs(s,"fastlottie_blend_solid_v2",[r,a.b,b,c,d,q,f,g,h],t.H)
return!0},
tf(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var s,r=a.c,q=d.c
if(r==null||q==null||e<=0||f<=0||i<=0||j<=0||c<=0||b<0||g<0||h<0||g+i>e||h+j>f||d.b<e*f||b+(j-1)*c+i>a.b)return!1
$.ae=$.ae+1
s=$.q
s.toString
A.cs(s,"fastlottie_inner_shadow",[r,b,c,q,e,f,g,h,i,j,k,l,m,n,o,p],t.H)
return!0},
te(a,b,c,d,e,f,g,h,i,j,k,l,m,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n=a.c
if(n==null||e.b==null||g.c==null||d<=0||f<0||f*2>e.a||g.b<1024)return!1
if(f===0||h<=0)return!0
s=h>255?255:h
$.ae=$.ae+1
r=$.q
r.toString
q=a.b
p=e.b
p.toString
o=g.c
o.toString
A.cs(r,"fastlottie_gradient_spans_v2",[n,q,b,c,d,p,f,o,s,i,j?1:0,k,l,m,a0,a1,a2,a3,a4,a5,a6],t.H)
return!0},
td(a,b,c,d,e,f,g,h,i,j,k,l){var s,r,q=a.c,p=e.c,o=f.c,n=!0
if(q!=null)if(p!=null)if(o!=null)if(g>0)if(h>0)if(d>0)if(i>=b)if(j>=c){n=g*h
n=e.b<n||f.b<n}if(n)return!1
n=i-b
if((j-c)*d+n<0||(j+h-1-c)*d+n+g>a.b)return!1
$.ae=$.ae+1
n=$.q
n.toString
s=a.b
r=k?1:0
A.cs(n,"fastlottie_composite_matte",[q,s,b,c,d,p,o,g,h,i,j,r,l?1:0],t.H)
return!0},
pu(){var s,r=$.q==null
if(r)return null
s=A.j($.q.fl_dense_new())
return s!==0?new A.hU(s,A.c0(16)):null},
pt(){var s,r=$.ea
if(r!=null){$.di=$.di+1
return r}s=A.pu()
if(s==null)return null
$.ea=s
$.di=1
return s},
kJ:function kJ(){},
cI:function cI(a){var _=this
_.a=a
_.c=_.b=null
_.d=!1},
bq:function bq(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=!1},
hU:function hU(a,b){var _=this
_.a=a
_.b=b
_.Q=_.z=_.y=_.x=_.w=_.r=_.f=_.e=_.d=_.c=0
_.as=!1},
hW:function hW(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
hV:function hV(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m},
rR(b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=c0+b8,a9=c1+b9,b0=c5.a.gt(),b1=c5.b*2
for(s=b2.length,r=c4===0,q=!c3,p=b7.length,o=b6.length,n=b0.length,m=0;m<b1;m+=2){if(!(m<n))return A.a(b0,m)
l=b0[m]
k=l>>>16&65535
if(k<c1)continue
if(k>=a9)break
j=m+1
if(!(j<n))return A.a(b0,j)
i=b0[j]
h=l&65535
g=h<c0?c0:h
f=h+(i>>>8)
if(f>a8)f=a8
if(g>=f)continue
e=(i&255)+1
d=(k-c1)*b8-c0
c=(k-b4)*b5-b3
for(j=e!==256,b=g;b<f;++b){a=d+b
if(!(a>=0&&a<o))return A.a(b6,a)
a0=b6[a]
if(a0===0)continue
if(!(a<p))return A.a(b7,a)
a1=b7[a]
if(q){a2=a1>>>24
a3=c2?255-a2:a2}else{a4=19595*(a1>>>16&255)+38470*(a1>>>8&255)+7471*(a1&255)+32768>>>16
a5=a4>255?255:a4
a3=c2?255-a5:a5}if(a3===0)continue
a6=a3===255?a0:A.Q(a0,a3)
if(j)a6=A.aj(a6,e)
if(a6===0)continue
a7=c+b
if(r){if(!(a7>=0&&a7<s))return A.a(b2,a7)
a=A.x(a6,b2[a7])}else{if(!(a7>=0&&a7<s))return A.a(b2,a7)
a=A.bt(a6,b2[a7],c4)}b2.$flags&2&&A.d(b2)
if(!(a7>=0&&a7<s))return A.a(b2,a7)
b2[a7]=a}}},
rQ(a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
if(a7<=0||a8<=0)return
s=a9-a2
r=a7*a8
if(a4<=0||b0<a3||s<0||s+a7>a4||(b0-a3)*a4+s<0||(b0+a8-1-a3)*a4+s+a7>a1.length||r>a5.length||r>a6.length)return
q=!b2
if(q&&b3===0){if(!b1){A.qR(a1,a3,a4,s,a5,a6,a7,a8,b0)
return}A.qS(a1,a3,a4,s,a5,a6,a7,a8,b0)
return}for(p=a1.length,o=b3===0,n=a6.length,m=a5.length,l=0;l<a8;++l){k=l*a7
j=(b0+l-a3)*a4+s
for(i=0;i<a7;++i){h=k+i
if(!(h>=0&&h<m))return A.a(a5,h)
g=a5[h]
if(g===0)continue
if(!(h<n))return A.a(a6,h)
f=a6[h]
if(q){e=f>>>24
d=b1?255-e:e}else{c=19595*(f>>>16&255)+38470*(f>>>8&255)+7471*(f&255)+32768>>>16
b=c>255?255:c
d=b1?255-b:b}if(d===0)continue
a=d===255?g:A.Q(g,d)
a0=j+i
if(o){if(!(a0>=0&&a0<p))return A.a(a1,a0)
h=A.x(a,a1[a0])}else{if(!(a0>=0&&a0<p))return A.a(a1,a0)
h=A.bt(a,a1[a0],b3)}a1.$flags&2&&A.d(a1)
if(!(a0>=0&&a0<p))return A.a(a1,a0)
a1[a0]=h}}},
qR(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b6-3
for(s=b4.length,r=b5.length,q=b0.length,p=0;p<b7;++p){o=p*b6
n=(b8+p-b1)*b2+b3
for(m=0;m<a9;){l=o+m
if(!(l>=0&&l<s))return A.a(b4,l)
k=b4[l]
j=l+1
if(!(j<s))return A.a(b4,j)
i=b4[j]
h=l+2
if(!(h<s))return A.a(b4,h)
g=b4[h]
f=l+3
if(!(f<s))return A.a(b4,f)
e=b4[f]
if((k|i|g|e)>>>0===0){m+=4
continue}if(!(l<r))return A.a(b5,l)
d=b5[l]
if(!(j<r))return A.a(b5,j)
c=b5[j]
if(!(h<r))return A.a(b5,h)
b=b5[h]
if(!(f<r))return A.a(b5,f)
a=b5[f]
if(((d|c|b|a)&4278190080)>>>0===0){m+=4
continue}a0=n+m
if((d&c&b&a)>>>0>=4278190080){if((k&i&g&e)>>>0>=4278190080){b0.$flags&2&&A.d(b0)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
b0[a0]=k
j=a0+1
if(!(j<q))return A.a(b0,j)
b0[j]=i
i=a0+2
if(!(i<q))return A.a(b0,i)
b0[i]=g
g=a0+3
if(!(g<q))return A.a(b0,g)
b0[g]=e}else{if(k!==0){if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.x(k,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}if(i!==0){j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
i=A.x(i,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=i}if(g!==0){j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
g=A.x(g,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=g}if(e!==0){j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
e=A.x(e,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=e}}m+=4
continue}a1=d>>>24
if(k!==0&&a1!==0){a2=a1===255?k:A.Q(k,a1)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.x(a2,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}a3=c>>>24
if(i!==0&&a3!==0){a2=a3===255?i:A.Q(i,a3)
j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.x(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a4=b>>>24
if(g!==0&&a4!==0){a2=a4===255?g:A.Q(g,a4)
j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.x(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a5=a>>>24
if(e!==0&&a5!==0){a2=a5===255?e:A.Q(e,a5)
j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.x(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}m+=4}while(m<b6){j=o+m
if(!(j>=0&&j<s))return A.a(b4,j)
a6=b4[j]
if(a6!==0){if(!(j<r))return A.a(b5,j)
a7=b5[j]>>>24
if(a7!==0){a2=a7===255?a6:A.Q(a6,a7)
a8=n+m
if(!(a8>=0&&a8<q))return A.a(b0,a8)
j=A.x(a2,b0[a8])
b0.$flags&2&&A.d(b0)
b0[a8]=j}}++m}}},
qS(b0,b1,b2,b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=b6-3
for(s=b4.length,r=b5.length,q=b0.length,p=0;p<b7;++p){o=p*b6
n=(b8+p-b1)*b2+b3
for(m=0;m<a9;){l=o+m
if(!(l>=0&&l<s))return A.a(b4,l)
k=b4[l]
j=l+1
if(!(j<s))return A.a(b4,j)
i=b4[j]
h=l+2
if(!(h<s))return A.a(b4,h)
g=b4[h]
f=l+3
if(!(f<s))return A.a(b4,f)
e=b4[f]
if((k|i|g|e)>>>0===0){m+=4
continue}if(!(l<r))return A.a(b5,l)
d=b5[l]
if(!(j<r))return A.a(b5,j)
c=b5[j]
if(!(h<r))return A.a(b5,h)
b=b5[h]
if(!(f<r))return A.a(b5,f)
a=b5[f]
if((d&c&b&a)>>>0>=4278190080){m+=4
continue}a0=n+m
if(((d|c|b|a)&4278190080)>>>0===0){if((k&i&g&e)>>>0>=4278190080){b0.$flags&2&&A.d(b0)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
b0[a0]=k
j=a0+1
if(!(j<q))return A.a(b0,j)
b0[j]=i
i=a0+2
if(!(i<q))return A.a(b0,i)
b0[i]=g
g=a0+3
if(!(g<q))return A.a(b0,g)
b0[g]=e}else{if(k!==0){if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.x(k,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}if(i!==0){j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
i=A.x(i,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=i}if(g!==0){j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
g=A.x(g,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=g}if(e!==0){j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
e=A.x(e,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=e}}m+=4
continue}a1=255-(d>>>24)
if(k!==0&&a1!==0){a2=a1===255?k:A.Q(k,a1)
if(!(a0>=0&&a0<q))return A.a(b0,a0)
j=A.x(a2,b0[a0])
b0.$flags&2&&A.d(b0)
b0[a0]=j}a3=255-(c>>>24)
if(i!==0&&a3!==0){a2=a3===255?i:A.Q(i,a3)
j=a0+1
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.x(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a4=255-(b>>>24)
if(g!==0&&a4!==0){a2=a4===255?g:A.Q(g,a4)
j=a0+2
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.x(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}a5=255-(a>>>24)
if(e!==0&&a5!==0){a2=a5===255?e:A.Q(e,a5)
j=a0+3
if(!(j>=0&&j<q))return A.a(b0,j)
h=A.x(a2,b0[j])
b0.$flags&2&&A.d(b0)
b0[j]=h}m+=4}while(m<b6){j=o+m
if(!(j>=0&&j<s))return A.a(b4,j)
a6=b4[j]
if(a6!==0){if(!(j<r))return A.a(b5,j)
a7=255-(b5[j]>>>24)
if(a7!==0){a2=a7===255?a6:A.Q(a6,a7)
a8=n+m
if(!(a8>=0&&a8<q))return A.a(b0,a8)
j=A.x(a2,b0[a8])
b0.$flags&2&&A.d(b0)
b0[a8]=j}}++m}}},
rP(b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6=null,b7={}
b7.a=b7.b=null
s=c5.a
b7.b=s[0]
r=s[1]
b7.a=s[2]
q=s[3]
s=d0.a
p=s[0]
o=s[1]
n=s[2]
m=s[3]
l=b8>>>24
k=new A.kA(b7,d6,d1,c1,d3,d4,A.tm(),A.aF((255-(b8>>>16&255))*l),A.aF((255-(b8>>>8&255))*l),A.aF((255-(b8&255))*l))
if(d7!=null){j=d7.a.gt()
i=d7.b*2
if(d5){for(s=c1.length,h=j.length,g=0;g<i;g+=2){if(!(g<h))return A.a(j,g)
f=j[g]
e=f>>>16&65535
if(e<o)continue
if(e>=m)break
d=g+1
if(!(d<h))return A.a(j,d)
c=j[d]
b=f&65535
a=b<p?p:b
a0=b+(c>>>8)
if(a0>n)a0=n
if(a>=a0)continue
a1=e+d2
a2=a1+1
a3=a1>=r&&a1<q?(a1-c3)*c4-c2:b6
a4=a2>=r&&a2<q?(a2-c3)*c4-c2:b6
a5=(e-c3)*c4-c2
a6=(e-c8)*c9-c7
for(a7=a;a7<a0;++a7){d=a5+a7
if(!(d>=0&&d<s))return A.a(c1,d)
a8=c1[d]
if(a8===0)continue
B.k.j(c6,a6+a7,k.$4(a8,a7,a3,a4))}}for(s=b9===255,d=!s,a9=c6.length,g=0;g<i;g+=2){if(!(g<h))return A.a(j,g)
f=j[g]
e=f>>>16&65535
if(e<o)continue
if(e>=m)break
b0=g+1
if(!(b0<h))return A.a(j,b0)
c=j[b0]
b1=(c&255)+1
if(s&&b1===256)continue
b=f&65535
a=b<p?p:b
a0=b+(c>>>8)
if(a0>n)a0=n
if(a>=a0)continue
a6=(e-c8)*c9-c7
for(b0=b1!==256,a7=a;a7<a0;++a7){b2=a6+a7
if(!(b2>=0&&b2<a9))return A.a(c6,b2)
a8=c6[b2]
if(a8===0)continue
if(d)a8=A.Q(a8,b9)
if(b0)a8=A.aj(a8,b1)
c6.$flags&2&&A.d(c6)
c6[b2]=a8}}return}for(s=c6.length,h=c0===0,d=b9!==255,a9=c1.length,b0=j.length,g=0;g<i;g+=2){if(!(g<b0))return A.a(j,g)
f=j[g]
e=f>>>16&65535
if(e<o)continue
if(e>=m)break
b2=g+1
if(!(b2<b0))return A.a(j,b2)
c=j[b2]
b=f&65535
a=b<p?p:b
a0=b+(c>>>8)
if(a0>n)a0=n
if(a>=a0)continue
b1=(c&255)+1
a1=e+d2
a2=a1+1
a3=a1>=r&&a1<q?(a1-c3)*c4-c2:b6
a4=a2>=r&&a2<q?(a2-c3)*c4-c2:b6
a5=(e-c3)*c4-c2
a6=(e-c8)*c9-c7
for(b2=b1!==256,a7=a;a7<a0;++a7){b3=a5+a7
if(!(b3>=0&&b3<a9))return A.a(c1,b3)
a8=c1[b3]
if(a8===0)continue
a8=k.$4(a8,a7,a3,a4)
if(d)a8=A.Q(a8,b9)
if(b2)a8=A.aj(a8,b1)
if(a8===0)continue
b4=a6+a7
if(h){if(!(b4>=0&&b4<s))return A.a(c6,b4)
b3=A.x(a8,c6[b4])}else{if(!(b4>=0&&b4<s))return A.a(c6,b4)
b3=A.bt(a8,c6[b4],c0)}c6.$flags&2&&A.d(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=b3}}return}for(s=c6.length,h=c0===0,d=b9!==255,a9=c1.length,e=o;e<m;++e){a1=e+d2
a2=a1+1
a3=a1>=r&&a1<q?(a1-c3)*c4-c2:b6
a4=a2>=r&&a2<q?(a2-c3)*c4-c2:b6
a5=(e-c3)*c4-c2
a6=(e-c8)*c9-c7
for(a7=p;a7<n;++a7){b0=a5+a7
if(!(b0>=0&&b0<a9))return A.a(c1,b0)
a8=c1[b0]
if(a8===0)continue
a8=k.$4(a8,a7,a3,a4)
b4=a6+a7
if(d5){c6.$flags&2&&A.d(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=a8}else{if(d)a8=A.Q(a8,b9)
if(h){if(!(b4>=0&&b4<s))return A.a(c6,b4)
b0=A.x(a8,c6[b4])}else{if(!(b4>=0&&b4<s))return A.a(c6,b4)
b0=A.bt(a8,c6[b4],c0)}c6.$flags&2&&A.d(c6)
if(!(b4>=0&&b4<s))return A.a(c6,b4)
c6[b4]=b0}}}if(d5&&d)for(e=o;e<m;++e){b5=(e-c8)*c9-c7
for(a7=p;a7<n;++a7){h=b5+a7
if(!(h>=0&&h<s))return A.a(c6,h)
d=A.Q(c6[h],b9)
c6.$flags&2&&A.d(c6)
c6[h]=d}}},
rY(b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=c4.a,a7=a6[0],a8=a6[1],a9=a6[2],b0=a6[3],b1=a6[4],b2=a6[5],b3=c8.a,b4=c8.b,b5=1-b3*b3-b4*b4
if(!(b5>1e-12)||!(c7>0)||!isFinite(c7))return
s=a7/c7
r=a8/c7
q=c0.a.gt()
for(a6=b6.length,p=c3===0,o=c2!==255,n=c1.length,m=q.length,l=0;l<c0.b*2;l+=2){if(!(l<m))return A.a(q,l)
k=q[l]
j=l+1
if(!(j<m))return A.a(q,j)
i=q[j]
h=k&65535
g=k>>>16&65535
f=(i&255)+1
j=h+0.5
e=g+0.5
d=(a7*j+a9*e+b1-c5)/c7-b3
c=(a8*j+b0*e+b2-c6)/c7-b4
b=(g-b8)*b9+h-b7
a=b+(i>>>8)
for(j=f!==256,a0=b;a0<a;++a0,d+=s,c+=r){a1=d*b3+c*b4
a2=a1*a1+b5*(d*d+c*c)
a3=(a1+(a2>0?Math.sqrt(a2):0))/b5
if(!(a3>0))a4=0
else a4=a3>=1?1023:B.d.I(a3*1023+0.5)
if(!(a4>=0&&a4<n))return A.a(c1,a4)
a5=c1[a4]
if(o)a5=A.Q(a5,c2)
if(j)a5=A.aj(a5,f)
if(p){if(!(a0>=0&&a0<a6))return A.a(b6,a0)
e=A.x(a5,b6[a0])}else{if(!(a0>=0&&a0<a6))return A.a(b6,a0)
e=A.bt(a5,b6[a0],c3)}b6.$flags&2&&A.d(b6)
if(!(a0>=0&&a0<a6))return A.a(b6,a0)
b6[a0]=e}}},
kA:function kA(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
es(a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=65536
if(a9===4){A.ii(a6,a7,a8)
return}a8.n(0)
s=a6.a.gt()
r=a7.a.gt()
q=a6.b*2
p=a7.b*2
o=t.a
n=0
m=0
for(;;){l=n<q
if(!(l||m<p))break
if(l){if(!(n>=0&&n<s.length))return A.a(s,n)
k=s[n]}else k=0
j=m<p
if(j){if(!(m>=0&&m<r.length))return A.a(r,m)
i=r[m]}else i=0
h=l?k>>>16&65535:a5
g=j?i>>>16&65535:a5
f=Math.min(h,g)
e=h===f?k&65535:a5
d=g===f?i&65535:a5
c=Math.min(e,d)
while(c<65536){if(e<=c){l=n+1
if(!(l>=0&&l<s.length))return A.a(s,l)
b=s[l]
a=(b&255)+1
a0=e+(b>>>8)}else{a0=e
a=0}if(d<=c){l=m+1
if(!(l>=0&&l<r.length))return A.a(r,l)
b=r[l]
a1=(b&255)+1
a0=Math.min(a0,d+(b>>>8))}else{a0=Math.min(a0,d)
a1=0}a2=a*a1+128>>>8
switch(a9){case 2:l=a+a1-a2
break
case 3:l=a-a2
break
default:l=a+a1-2*a2
break}if(a8.bV(f,c,a0-c,l)){l=a6.a
if(l.d)s=$.cx()
else{j=l.b
if(j!=null){a3=o.a(A.G($.q.memory).buffer)
a4=l.a
l=new Int32Array(a3,j,a4)
s=l}else{l=l.c
l.toString
s=l}}l=a7.a
if(l.d)r=$.cx()
else{j=l.b
if(j!=null){a3=o.a(A.G($.q.memory).buffer)
a4=l.a
l=new Int32Array(a3,j,a4)
r=l}else{l=l.c
l.toString
r=l}}}l=a===0
if(!l){j=n+1
if(!(j>=0&&j<s.length))return A.a(s,j)
j=e+(s[j]>>>8)===a0}else j=!1
if(j){n+=2
j=n<q
if(j){if(!(n>=0&&n<s.length))return A.a(s,n)
b=s[n]}else b=0
e=j&&(b>>>16&65535)===f?b&65535:a5}j=a1!==0
if(j){a3=m+1
if(!(a3>=0&&a3<r.length))return A.a(r,a3)
a3=d+(r[a3]>>>8)===a0}else a3=!1
if(a3){m+=2
a3=m<p
if(a3){if(!(m>=0&&m<r.length))return A.a(r,m)
b=r[m]}else b=0
d=a3&&(b>>>16&65535)===f?b&65535:a5}c=!l||j?a0:Math.min(e,d)
if(e===65536&&d===65536)break}}},
n0(a,b,c){var s,r,q,p,o
if(b>=32){if(0>=a.length)return A.a(a,0)
s=(a[0]>>>16&65535)>=c}else s=!0
if(s)return 0
for(s=a.length,r=b,q=0;q<r;){p=B.b.K(q+r,1)
o=p*2
if(!(o<s))return A.a(a,o)
if((a[o]>>>16&65535)<c)q=p+1
else r=p}return q*2},
ii(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g
c.n(0)
s=a.b
if(s===0||b.b===0)return
if(!(a.c<b.e&&b.c<a.e&&a.d<b.f&&b.d<a.f))return
r=s*2
q=b.b*2
p=Math.min(a.f,b.f)
o=a.a.gt()
n=b.a.gt()
if(r>o.length||q>n.length)return
m=$.or()
s=A.n0(o,a.b,b.d)
m.$flags&2&&A.d(m)
m[0]=s
m[1]=A.n0(n,b.b,a.d)
m[2]=0
m[3]=2147483647
m[4]=0
m[5]=-1
m[6]=-1
m[7]=0
l=c.a.gt()
s=t.a
for(;;){if(!(m[0]<r&&m[1]<q))break
k=m[2]
if(k>=(l.length&4294967294)>>>0){c.b=B.b.K(k,1)
k=c.a
if(k.d)j=$.cx()
else{j=k.b
if(j!=null){i=s.a(A.G($.q.memory).buffer)
h=k.a
j=new Int32Array(i,j,h)}else{j=k.c
j.toString}}k.aN(Math.max(2,j.length*2),c.b*2)
j=a.a
if(j.d)o=$.cx()
else{k=j.b
if(k!=null){i=s.a(A.G($.q.memory).buffer)
h=j.a
k=new Int32Array(i,k,h)
o=k}else{k=j.c
k.toString
o=k}}k=b.a
if(k.d)n=$.cx()
else{j=k.b
if(j!=null){i=s.a(A.G($.q.memory).buffer)
h=k.a
k=new Int32Array(i,j,h)
n=k}else{k=k.c
k.toString
n=k}}k=c.a
if(k.d)l=$.cx()
else{j=k.b
if(j!=null){i=s.a(A.G($.q.memory).buffer)
h=k.a
k=new Int32Array(i,j,h)
l=k}else{k=k.c
k.toString
l=k}}if(r>o.length||q>n.length)return}if(!A.pM(o,r,n,q,l,(l.length&4294967294)>>>0,p,m))break}g=m[2]
if(g===0)return
c.b=B.b.K(g,1)
c.c=m[3]
if(0>=l.length)return A.a(l,0)
c.d=l[0]>>>16&65535
c.e=m[4]
c.f=m[5]+1},
pM(b0,b1,b2,b3,b4,b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=b7[0],a=b7[1],a0=b7[2],a1=b7[3],a2=b7[4],a3=b7[5],a4=b7[6],a5=b7[7],a6=b0.length,a7=b2.length,a8=b4.$flags|0,a9=b4.length
for(;;){s=!1
if(!(b<b1&&a<b3))break
A:{if(!(b>=0&&b<a6))return A.a(b0,b)
r=b0[b]
if(!(a>=0&&a<a7))return A.a(b2,a)
q=b2[a]
p=r>>>16&65535
o=q>>>16&65535
if(p<o){b+=2
break A}if(o<p){a+=2
break A}if(p>=b6)break
n=r&65535
m=q&65535
l=b+1
if(!(l<a6))return A.a(b0,l)
k=b0[l]
l=a+1
if(!(l<a7))return A.a(b2,l)
j=b2[l]
i=n+(k>>>8)
h=m+(j>>>8)
g=n>m?n:m
f=i<h?i:h
if(f>g){e=((k&255)+1)*((j&255)+1)+128>>>8
if(e>0){d=f-g<<8>>>0
if(a3===p&&a4===g&&a5===e){l=a0-1
if(!(l>=0&&l<a9))return A.a(b4,l)
c=b4[l]
a8&2&&A.d(b4)
b4[l]=c+d}else{if(a0>=b5){s=!0
break}a8&2&&A.d(b4)
if(!(a0>=0&&a0<a9))return A.a(b4,a0)
b4[a0]=(p<<16|g)>>>0
l=a0+1
if(!(l<a9))return A.a(b4,l)
b4[l]=(d|e-1)>>>0
a0+=2
if(g<a1)a1=g
a5=e
a3=p}if(f>a2)a2=f
a4=f}}if(i<=h)b+=2
if(h<=i)a+=2}}b7.$flags&2&&A.d(b7)
if(0>=8)return A.a(b7,0)
b7[0]=b
if(1>=8)return A.a(b7,1)
b7[1]=a
if(2>=8)return A.a(b7,2)
b7[2]=a0
if(3>=8)return A.a(b7,3)
b7[3]=a1
if(4>=8)return A.a(b7,4)
b7[4]=a2
if(5>=8)return A.a(b7,5)
b7[5]=a3
if(6>=8)return A.a(b7,6)
b7[6]=a4
if(7>=8)return A.a(b7,7)
b7[7]=a5
return s},
mH(a){var s=$.on(),r=new Int32Array(0)
return new A.hI(Math.max(64,a),s,s,s,s,s,r)},
e0(a){if(a>=-1048576&&a<=1048576)return B.d.V(a*256)
if(!isFinite(a))return 0
return a>0?268435456:-268435456},
ll(a,b){var s=B.b.P(Math.abs(a)+256,512)
if(!b)return s>=256?256:s
s&=511
return s>256?512-s:s},
aT:function aT(a){var _=this
_.a=a
_.b=0
_.d=_.c=2147483647
_.f=_.e=0},
hI:function hI(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=0
_.w=g
_.x=null
_.Q=_.z=_.y=0
_.at=_.as=!1
_.ax=0
_.ay=-1
_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=0
_.k1=-1
_.p2=_.p1=_.ok=_.k4=_.k3=_.k2=0
_.p3=!1},
ik:function ik(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.y=_.x=_.w=_.r=_.f=0
_.as=_.Q=_.z=!1
_.ch=_.ay=_.ax=_.at=null},
cf(a,b){var s,r,q
if(b<=0)return
s=$.os()
if(b<=16384){B.k.v(a,0,b,s)
return}for(r=0;r<b;r=q){q=r+16384
B.k.v(a,r,q<b?q:b,s)}},
nd(a,b,c,d){if(a===0)return 0
if(a===255)return(b<<16|c<<8|d|4278190080)>>>0
return(a<<24|B.b.P(b*a+127,255)<<16|B.b.P(c*a+127,255)<<8|B.b.P(d*a+127,255))>>>0},
aj(a,b){if(b>=256)return a
if(b<=0||a===0)return 0
return((a&16711935)*b+8388736>>>8&16711935|(a>>>8&16711935)*b+8388736&4278255360)>>>0},
x(a,b){var s,r,q,p
if(a===0)return b
s=a>>>24
if(s===255||b===0)return a
r=255-s
q=(b&16711935)*r+8388736
p=(b>>>8&16711935)*r+8388736
return a+((B.b.K(q+(B.b.K(q,8)&16711935),8)&16711935|p+(B.b.K(p,8)&16711935)&4278255360)>>>0)},
Q(a,b){var s,r
if(b>=255)return a
if(b<=0||a===0)return 0
s=(a&16711935)*b+8388736
r=(a>>>8&16711935)*b+8388736
return(B.b.K(s+(B.b.K(s,8)&16711935),8)&16711935|r+(B.b.K(r,8)&16711935)&4278255360)>>>0},
nc(a,b,c,d,e,f,g,h,i){var s,r,q,p,o,n,m,l,k
if(f===0||e.b===0)return
if(g!=null&&A.tk(g,b,c,d,e.a,e.b,f))return
s=e.b*2
r=e.a.gt()
for(q=r.length,p=0;p<s;p+=2){if(!(p<q))return A.a(r,p)
o=r[p]
n=p+1
if(!(n<q))return A.a(r,n)
m=r[n]
l=(m&255)+1
k=l===256?f:A.aj(f,l)
if(k===0)continue
A.ce(a,null,null,((o>>>16&65535)-c)*d+((o&65535)-b),m>>>8,k)}},
pW(a,b,c,d){var s,r,q,p,o,n=c-3
for(s=a.$flags|0,r=b;r<n;){s&2&&A.d(a)
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
a[r]=d
p=r+1
if(!(p<q))return A.a(a,p)
a[p]=d
p=r+2
if(!(p<q))return A.a(a,p)
a[p]=d
p=r+3
if(!(p<q))return A.a(a,p)
a[p]=d
r+=4}for(;r<c;r=o){o=r+1
s&2&&A.d(a)
if(!(r>=0&&r<a.length))return A.a(a,r)
a[r]=d}},
pT(a,b,c,d,e){var s,r,q,p
for(s=a.length,r=b;r<c;++r){if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=q===0?d:A.pX(d,q,e)
a.$flags&2&&A.d(a)
a[r]=p}},
ce(a,b,c,d,e,f){var s,r
if(f===0||e<=0)return
s=d+e
if(d<0||s>a.length)return
r=f>>>24
if(r===255)A.pW(a,d,s,f)
else A.pT(a,d,s,f,255-r)},
pX(a,b,c){var s=(b&16711935)*c+8388736,r=(b>>>8&16711935)*c+8388736
return a+((B.b.K(s+(B.b.K(s,8)&16711935),8)&16711935|r+(B.b.K(r,8)&16711935)&4278255360)>>>0)},
pZ(c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3=null
if(d0===0||c8.b===0)return
s=d9-d7
r=e0-d8
q=s*s+r*r
if(q<=1e-12){if(0>=c9.length)return A.a(c9,0)
p=c9[0]
A.nc(c4,c5,c6,c7,c8,d0<255?A.Q(p,d0):p,c3,c3,c3)
return}o=1/q
n=(d1*s+d2*r)*o
m=c8.b*2
l=c8.a.gt()
k=d0>=255
j=c9.length
if(k){if(0>=j)return A.a(c9,0)
i=c9[0]}else{if(0>=j)return A.a(c9,0)
i=A.Q(c9[0],d0)}if(k){if(1023>=j)return A.a(c9,1023)
h=c9[1023]}else{if(1023>=j)return A.a(c9,1023)
h=A.Q(c9[1023],d0)}g=new A.iv(c4,c3,c3)
for(f=n===0,e=l.length,d=c4.length,c=j<1024,b=n<=0,a=n>=0,a0=c4.$flags|0,a1=c3,a2=0,a3=0,a4=0/0,a5=0/0,a6=0;a6<m;a6+=2){if(!(a6<e))return A.a(l,a6)
a7=l[a6]
a8=a6+1
if(!(a8<e))return A.a(l,a8)
a9=l[a8]
b0=a7>>>16&65535
b1=a7&65535
b2=a9>>>8
b3=(a9&255)+1
b4=b0+0.5
b5=b1+0.5
b6=((d1*b5+d3*b4+d5-d7)*s+(d2*b5+d4*b4+d6-d8)*r)*o
b7=(b0-c6)*c7+(b1-c5)
b8=b7+b2
if(b7<0||b8>d||c)continue
if(f){if(!(b6>0))b9=0
else b9=b6>=1?1023:B.d.I(b6*1023+0.5)
if(k){if(!(b9>=0&&b9<j))return A.a(c9,b9)
c0=c9[b9]}else{if(!(b9>=0&&b9<j))return A.a(c9,b9)
c0=A.Q(c9[b9],d0)}g.$3(b3===256?c0:A.aj(c0,b3),b7,b2)
continue}a8=b2>=16
if(a8&&b3===256&&k){c1=b2===a3
c2=!1
if(c1)if(b6===a4)if(a1==null){a1=A.is(c9)
c2=a1}else c2=a1
if(c2){B.k.R(c4,b7,b8,c4,a2)
a2=b7
continue}c2=!1
if(c1)if(b7>=a2+a3)if(isFinite(a5))if(b6===a4+n)if(a1==null){a1=A.is(c9)
c1=a1}else c1=a1
else c1=c2
else c1=c2
else c1=c2
else c1=c2
if(c1){a8=b8-1
B.k.R(c4,b7,a8,c4,a2+1)
if(!(a5>0))c1=0
else c1=a5>=1?1023:B.d.I(a5*1023+0.5)
if(!(c1>=0&&c1<j))return A.a(c9,c1)
c1=c9[c1]
a0&2&&A.d(c4)
if(!(a8>=0&&a8<d))return A.a(c4,a8)
c4[a8]=c1
a5+=n
a4=b6
a2=b7
continue}a4=b6
a3=b2
a2=b7
a5=0/0}else a3=0
if(b6<=0&&b){g.$3(b3===256?i:A.aj(i,b3),b7,b2)
continue}if(b6>=1&&a){g.$3(b3===256?h:A.aj(h,b3),b7,b2)
continue}c1=!1
if(k)if(b3===256)if(a8)if(a1==null){a1=A.is(c9)
a8=a1}else a8=a1
else a8=c1
else a8=c1
else a8=c1
a5=A.pV(c4,c9,b7,b8,b6,n,b3,d0,k,a8)}},
is(a){var s,r
for(s=a.length,r=0;r<1024;++r){if(!(r<s))return A.a(a,r)
if(a[r]<4278190080)return!1}return!0},
pV(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=1023,a5=b2===256
if(a5&&b4){s=a9-3
for(a5=a6.length,r=!b5,q=a7.length,p=a6.$flags|0,o=a8;o<s;b0=k){n=b0+b1
m=n+b1
l=m+b1
k=l+b1
j=b0>0
if(j&&b0<1&&l>0&&l<1){i=B.d.I(b0*1023+0.5)
h=B.d.I(n*1023+0.5)
g=B.d.I(m*1023+0.5)
f=B.d.I(l*1023+0.5)}else{if(!j)i=0
else i=b0>=1?a4:B.d.I(b0*1023+0.5)
if(!(n>0))h=0
else h=n>=1?a4:B.d.I(n*1023+0.5)
if(!(m>0))g=0
else g=m>=1?a4:B.d.I(m*1023+0.5)
if(!(l>0))f=0
else f=l>=1?a4:B.d.I(l*1023+0.5)}if(!(i>=0&&i<q))return A.a(a7,i)
e=a7[i]
if(!(h>=0&&h<q))return A.a(a7,h)
d=a7[h]
if(!(g>=0&&g<q))return A.a(a7,g)
c=a7[g]
if(!(f>=0&&f<q))return A.a(a7,f)
b=a7[f]
j=!r||(e&d&c&b)>>>0>=4278190080
a=o+1
a0=o+2
a1=o+3
if(j){p&2&&A.d(a6)
if(!(o>=0&&o<a5))return A.a(a6,o)
a6[o]=e
if(!(a>=0&&a<a5))return A.a(a6,a)
a6[a]=d
if(!(a0>=0&&a0<a5))return A.a(a6,a0)
a6[a0]=c
if(!(a1>=0&&a1<a5))return A.a(a6,a1)
a6[a1]=b}else{if(!(o>=0&&o<a5))return A.a(a6,o)
j=A.x(e,a6[o])
p&2&&A.d(a6)
a6[o]=j
if(!(a>=0&&a<a5))return A.a(a6,a)
a6[a]=A.x(d,a6[a])
if(!(a0>=0&&a0<a5))return A.a(a6,a0)
a6[a0]=A.x(c,a6[a0])
if(!(a1>=0&&a1<a5))return A.a(a6,a1)
a6[a1]=A.x(b,a6[a1])}o+=4}while(o<a9){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.d.I(b0*1023+0.5)
if(!(a2>=0&&a2<q))return A.a(a7,a2)
r=a7[a2]
if(!(o>=0&&o<a5))return A.a(a6,o)
r=A.x(r,a6[o])
p&2&&A.d(a6)
a6[o]=r
b0+=b1;++o}}else if(b4)for(a5=a7.length,r=a6.length,q=a6.$flags|0,o=a8;o<a9;){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.d.I(b0*1023+0.5)
if(!(a2>=0&&a2<a5))return A.a(a7,a2)
p=A.aj(a7[a2],b2)
if(!(o>=0&&o<r))return A.a(a6,o)
p=A.x(p,a6[o])
q&2&&A.d(a6)
a6[o]=p
b0+=b1;++o}else if(a5)for(a5=a7.length,r=a6.length,q=a6.$flags|0,o=a8;o<a9;){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.d.I(b0*1023+0.5)
if(!(a2>=0&&a2<a5))return A.a(a7,a2)
p=A.Q(a7[a2],b3)
if(!(o>=0&&o<r))return A.a(a6,o)
p=A.x(p,a6[o])
q&2&&A.d(a6)
a6[o]=p
b0+=b1;++o}else for(a5=a7.length,r=a6.length,q=a6.$flags|0,o=a8;o<a9;){if(!(b0>0))a2=0
else a2=b0>=1?a4:B.d.I(b0*1023+0.5)
if(!(a2>=0&&a2<a5))return A.a(a7,a2)
a3=A.aj(A.Q(a7[a2],b3),b2)
if(!(o>=0&&o<r))return A.a(a6,o)
p=A.x(a3,a6[o])
q&2&&A.d(a6)
a6[o]=p
b0+=b1;++o}return b0},
q_(f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1=null
if(f8===0||f6.b===0)return
if(f7.length<1024)return
s=g7-g5
r=g8-g6
q=1/Math.max(0.001,Math.sqrt(s*s+r*r))
p=f9*q
o=g0*q
n=g1*q
m=g2*q
l=(g3-g5)*q
k=(g4-g6)*q
j=f6.b*2
i=f6.a.gt()
h=f8<255
g=f7[1023]
f=h?A.Q(g,f8):g
e=g>=4278190080
d=o===0
c=!h
b=c&&d&&n===0
for(a=i.length,a0=f2.length,a1=p!==0,a2=f1,a3=0;a3<j;a3+=2){if(!(a3<a))return A.a(i,a3)
a4=i[a3]
a5=a3+1
if(!(a5<a))return A.a(i,a5)
a6=i[a5]
a7=a4>>>16&65535
a8=a4&65535
a9=a6>>>8
b0=(a6&255)+1
b1=a7+0.5
b2=a8+0.5
b3=p*b2+n*b1+l
b4=o*b2+m*b1+k
a5=a8-f3
b5=(a7-f4)*f5+a5
b6=b5+a9
if(b5<0||b6>a0)continue
if(d&&a1){b7=b0===256
b8=b7?f:A.aj(f,b0)
b9=b4*b4
if(!(b9<1)){c0=b8!==0
if(c0)A.ce(f2,f1,f1,b5,a9,b8)
c1=!1
if(b)if(b7){b7=a3+2
if(b7<j)if(a8>=f3)if(a5+a9<=f5){if(a3!==0){a5=a3-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
a5=(i[a5]>>>16&65535)<a7}else a5=!0
if(a5){if(!(b7<a))return A.a(i,b7)
a5=(i[b7]>>>16&65535)>a7}else a5=c1}else a5=c1
else a5=c1
else a5=c1}else a5=c1
else a5=c1
if(a5){a5=j-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
c2=i[a5]
c3=c2>>>16&65535
b7=!1
if(c3>a7)if((c2&65535)===a8){c1=j-1
if(!(c1<a))return A.a(i,c1)
if(i[c1]===a6)if(a5!==a3+2){b7=j-4
if(!(b7>=0&&b7<a))return A.a(i,b7)
b7=(i[b7]>>>16&65535)<c3}else b7=!0}if(b7){c4=m*(c3+0.5)+k
c5=(c3-f4)*f5+a8-f3
if((c4===b4||c4===-b4)&&c5>=b6&&c5+a9<=a0){if(c0)A.ce(f2,f1,f1,c5,a9,b8)
j=a5}}}continue}c6=Math.sqrt(1-b9)
c7=(-c6-b3)/p
c8=(c6-b3)/p
c9=c7<c8?c7:c8
d0=c7>c8?c7:c8
if(c9>2){d1=B.d.b0(c9)-2
if(d1>a9)d1=a9}else d1=0
if(d0<a9-2){d2=B.d.bz(d0)+2
if(d2<d1)d2=d1
if(d2>a9)d2=a9}else d2=a9
c0=a9>=16
d3=!1
d4=0
d5=0
d6=0
if(c0&&d1<d2){d7=-2*b3/p
if(Math.abs(d7)<1e9){d8=B.d.V(d7)
d9=B.b.K(d8+1,1)
e0=B.b.K(d8+2,1)
if(d8>=0)if(d9>d1){if(e0<=d2){c1=d8-d1
c1=c1<a9&&c1>=d2-1&&b3+d8*p===-b3&&b3+(d8-1)*p===-(b3+p)}else c1=d3
d3=c1}if(d3){d2=d8-d1+1
d6=e0
d5=d9
d4=d8}}}if(d1>0)for(;d1>0;d1=e1){e1=d1-1
e2=b3+e1*p
if(e2*e2+b9>=1)break
if(d3){c1=d4-e1
d3=c1<a9
if(d3)d2=c1+1}}c1=b8!==0
if(c1)e3=d1>0||d2<a9
else e3=!1
if(e3){if(d1>0)A.ce(f2,f1,f1,b5,d1,b8)
if(d2<a9)A.ce(f2,f1,f1,b5+d2,a9-d2,b8)}e3=!1
if(b)if(b7)if(c0){c0=a3+2
if(c0<j)if(a8>=f3)if(a5+a9<=f5){if(a3!==0){a5=a3-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
a5=(i[a5]>>>16&65535)<a7}else a5=!0
if(a5){if(!(c0<a))return A.a(i,c0)
a5=(i[c0]>>>16&65535)>a7}else a5=e3}else a5=e3
else a5=e3
else a5=e3}else a5=e3
else a5=e3
else a5=e3
e4=!1
c5=0
if(a5){a5=j-2
if(!(a5>=0&&a5<a))return A.a(i,a5)
c2=i[a5]
c3=c2>>>16&65535
c0=!1
if(c3>a7)if((c2&65535)===a8){e3=j-1
if(!(e3<a))return A.a(i,e3)
if(i[e3]===a6)if(a5!==a3+2){a5=j-4
if(!(a5>=0&&a5<a))return A.a(i,a5)
a5=(i[a5]>>>16&65535)<c3}else a5=!0
else a5=c0}else a5=c0
else a5=c0
if(a5){c4=m*(c3+0.5)+k
e5=(c3-f4)*f5+a8-f3
e4=(c4===b4||c4===-b4)&&e5>=b6&&e5+a9<=a0
c5=e4?e5:0}}if(d1<d2){e6=b3+d1*p
e7=(d3?d6:d2)-d1
a5=!1
if(c)if(b7)if(a2==null){a2=A.is(f7)
a5=a2}else a5=a2
if(a5){a5=b5+d1
A.n8(f2,a5,e7,f7,e6,b9,p)
if(d3)A.pU(f2,b5+(d4-d5+1),f2,a5,d5-d1)
if(e4){B.k.R(f2,c5,c5+a9,f2,b5)
j-=2}}else{a5=!1
if(c)if(b7)if(d3||e4){$.ml()
a5=e7<=2048}b7=b5+d1
if(a5){e8=$.ml()
A.n8(e8,0,e7,f7,e6,b9,p)
A.n5(f2,b7,e8,e7)
e9=d3?d5-d1:0
f0=d4-d5+1
if(d3)A.n7(f2,b5+f0,e8,e9)
if(e4){if(c1){if(d1>0)A.ce(f2,f1,f1,c5,d1,b8)
if(d2<a9)A.ce(f2,f1,f1,c5+d2,a9-d2,b8)}A.n5(f2,c5+d1,e8,e7)
if(d3)A.n7(f2,c5+f0,e8,e9)
j-=2}}else A.n9(f2,f7,b7,b5+d2,e6,b4,p,0,b0,f8,h,g,e)}}continue}if(a9>=8)if(!(Math.abs(b4)>=1&&b4*o>=0))a5=Math.abs(b3)>=1&&b3*p>=0
else a5=!0
else a5=!1
if(a5){b8=b0===256?f:A.aj(f,b0)
if(b8!==0)A.ce(f2,f1,f1,b5,a9,b8)}else A.n9(f2,f7,b5,b6,b3,b4,p,o,b0,f8,h,g,e)}},
n8(a,b,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=1023,d=b+a0,c=d-3
for(s=a1.length,r=b;r<c;a2=n){q=a2+a4
p=q+a4
o=p+a4
n=o+a4
m=Math.sqrt(a2*a2+a3)
l=Math.sqrt(q*q+a3)
k=Math.sqrt(p*p+a3)
j=Math.sqrt(o*o+a3)
i=!(m<1)?e:B.d.I(m*1023+0.5)
if(!(i>=0&&i<s))return A.a(a1,i)
i=a1[i]
a.$flags&2&&A.d(a)
h=a.length
if(!(r>=0&&r<h))return A.a(a,r)
a[r]=i
i=r+1
g=!(l<1)?e:B.d.I(l*1023+0.5)
if(!(g>=0&&g<s))return A.a(a1,g)
g=a1[g]
if(!(i<h))return A.a(a,i)
a[i]=g
g=r+2
k=!(k<1)?e:B.d.I(k*1023+0.5)
if(!(k>=0&&k<s))return A.a(a1,k)
k=a1[k]
if(!(g<h))return A.a(a,g)
a[g]=k
k=r+3
j=!(j<1)?e:B.d.I(j*1023+0.5)
if(!(j>=0&&j<s))return A.a(a1,j)
j=a1[j]
if(!(k<h))return A.a(a,k)
a[k]=j
r+=4}while(r<d){f=a2*a2+a3
k=!(f<1)?e:B.d.I(Math.sqrt(f)*1023+0.5)
if(!(k>=0&&k<s))return A.a(a1,k)
k=a1[k]
a.$flags&2&&A.d(a)
if(!(r>=0&&r<a.length))return A.a(a,r)
a[r]=k
a2+=a4;++r}},
pU(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=d+e-1,i=b+((e&4294967292)>>>0)
for(s=c.length,r=a.$flags|0,q=b;q<i;){if(!(j>=0&&j<s))return A.a(c,j)
p=c[j]
r&2&&A.d(a)
o=a.length
if(!(q>=0&&q<o))return A.a(a,q)
a[q]=p
p=q+1
n=j-1
if(!(n>=0))return A.a(c,n)
n=c[n]
if(!(p<o))return A.a(a,p)
a[p]=n
n=q+2
p=j-2
if(!(p>=0))return A.a(c,p)
p=c[p]
if(!(n<o))return A.a(a,n)
a[n]=p
p=q+3
n=j-3
if(!(n>=0))return A.a(c,n)
n=c[n]
if(!(p<o))return A.a(a,p)
a[p]=n
q+=4
j-=4}m=b+e
for(;q<m;j=k,q=l){l=q+1
k=j-1
if(!(j>=0&&j<s))return A.a(c,j)
p=c[j]
r&2&&A.d(a)
if(!(q>=0&&q<a.length))return A.a(a,q)
a[q]=p}},
n5(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=(d&4294967292)>>>0
for(s=a.length,r=a.$flags|0,q=b,p=0;p<e;){if(!(p<2048))return A.a(c,p)
o=c[p]
n=p+1
if(!(n<2048))return A.a(c,n)
m=c[n]
n=p+2
if(!(n<2048))return A.a(c,n)
l=c[n]
n=p+3
if(!(n<2048))return A.a(c,n)
k=c[n]
if((o|m|l|k)>>>0!==0){n=q+1
j=q+2
i=q+3
if((o&m&l&k)>>>0>=4278190080){r&2&&A.d(a)
if(!(q>=0&&q<s))return A.a(a,q)
a[q]=o
if(!(n>=0&&n<s))return A.a(a,n)
a[n]=m
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=l
if(!(i>=0&&i<s))return A.a(a,i)
a[i]=k}else{if(!(q>=0&&q<s))return A.a(a,q)
h=A.x(o,a[q])
r&2&&A.d(a)
a[q]=h
if(!(n>=0&&n<s))return A.a(a,n)
a[n]=A.x(m,a[n])
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=A.x(l,a[j])
if(!(i>=0&&i<s))return A.a(a,i)
a[i]=A.x(k,a[i])}}q+=4
p+=4}for(;p<d;p=g){g=p+1
if(!(p<2048))return A.a(c,p)
f=c[p]
if(f!==0){if(!(q>=0&&q<s))return A.a(a,q)
n=A.x(f,a[q])
r&2&&A.d(a)
a[q]=n}++q}},
n7(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a0-1,d=b+((a0&4294967292)>>>0)
for(s=a.length,r=a.$flags|0,q=b;q<d;){if(!(e>=0&&e<2048))return A.a(c,e)
p=c[e]
o=e-1
if(!(o>=0))return A.a(c,o)
n=c[o]
o=e-2
if(!(o>=0))return A.a(c,o)
m=c[o]
o=e-3
if(!(o>=0))return A.a(c,o)
l=c[o]
if((p|n|m|l)>>>0!==0){o=q+1
k=q+2
j=q+3
if((p&n&m&l)>>>0>=4278190080){r&2&&A.d(a)
if(!(q>=0&&q<s))return A.a(a,q)
a[q]=p
if(!(o>=0&&o<s))return A.a(a,o)
a[o]=n
if(!(k>=0&&k<s))return A.a(a,k)
a[k]=m
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=l}else{if(!(q>=0&&q<s))return A.a(a,q)
i=A.x(p,a[q])
r&2&&A.d(a)
a[q]=i
if(!(o>=0&&o<s))return A.a(a,o)
a[o]=A.x(n,a[o])
if(!(k>=0&&k<s))return A.a(a,k)
a[k]=A.x(m,a[k])
if(!(j>=0&&j<s))return A.a(a,j)
a[j]=A.x(l,a[j])}}q+=4
e-=4}h=b+a0
for(;q<h;e=g){g=e-1
if(!(e>=0&&e<2048))return A.a(c,e)
f=c[e]
if(f!==0){if(!(q>=0&&q<s))return A.a(a,q)
o=A.x(f,a[q])
r&2&&A.d(a)
a[q]=o}++q}},
n9(a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=1023,a5=b5===256&&!b7,a6=b0-3
if(a5){for(a5=a7.length,s=a8.length,r=b8!==0,q=a7.$flags|0,p=a9;p<a6;){o=b1*b1+b2*b2
b1+=b3
b2+=b4
n=b1*b1+b2*b2
b1+=b3
b2+=b4
m=b1*b1+b2*b2
b1+=b3
b2+=b4
l=b1*b1+b2*b2
b1+=b3
b2+=b4
if(o>=1&&n>=1&&m>=1&&l>=1){if(b9){q&2&&A.d(a7)
if(!(p>=0&&p<a5))return A.a(a7,p)
a7[p]=b8
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=b8
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=b8
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=b8}else if(r){if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.x(b8,a7[p])
q&2&&A.d(a7)
a7[p]=k
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=A.x(b8,a7[k])
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=A.x(b8,a7[k])
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=A.x(b8,a7[k])}p+=4
continue}j=Math.sqrt(o)
i=Math.sqrt(n)
h=Math.sqrt(m)
g=Math.sqrt(l)
k=!(j<1)?a4:B.d.I(j*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
f=a8[k]
k=!(i<1)?a4:B.d.I(i*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
e=a8[k]
k=!(h<1)?a4:B.d.I(h*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
d=a8[k]
k=!(g<1)?a4:B.d.I(g*1023+0.5)
if(!(k>=0&&k<s))return A.a(a8,k)
c=a8[k]
k=p+1
b=p+2
a=p+3
if((f&e&d&c)>>>0>=4278190080){q&2&&A.d(a7)
if(!(p>=0&&p<a5))return A.a(a7,p)
a7[p]=f
if(!(k>=0&&k<a5))return A.a(a7,k)
a7[k]=e
if(!(b>=0&&b<a5))return A.a(a7,b)
a7[b]=d
if(!(a>=0&&a<a5))return A.a(a7,a)
a7[a]=c}else{if(!(p>=0&&p<a5))return A.a(a7,p)
a0=A.x(f,a7[p])
q&2&&A.d(a7)
a7[p]=a0
if(!(k>=0&&k<a5))return A.a(a7,k)
a7[k]=A.x(e,a7[k])
if(!(b>=0&&b<a5))return A.a(a7,b)
a7[b]=A.x(d,a7[b])
if(!(a>=0&&a<a5))return A.a(a7,a)
a7[a]=A.x(c,a7[a])}p+=4}while(p<b0){a1=b1*b1+b2*b2
a2=!(a1<1)?a4:B.d.I(Math.sqrt(a1)*1023+0.5)
if(!(a2>=0&&a2<s))return A.a(a8,a2)
r=a8[a2]
if(!(p>=0&&p<a5))return A.a(a7,p)
r=A.x(r,a7[p])
q&2&&A.d(a7)
a7[p]=r
b1+=b3
b2+=b4;++p}}else{for(a5=a7.length,s=b5<256,r=a8.length,q=a7.$flags|0,p=a9;p<a6;){o=b1*b1+b2*b2
b1+=b3
b2+=b4
n=b1*b1+b2*b2
b1+=b3
b2+=b4
m=b1*b1+b2*b2
b1+=b3
b2+=b4
l=b1*b1+b2*b2
b1+=b3
b2+=b4
if(o>=1&&n>=1&&m>=1&&l>=1){c=b8
d=c
e=d
f=e}else{j=Math.sqrt(o)
i=Math.sqrt(n)
h=Math.sqrt(m)
g=Math.sqrt(l)
k=!(j<1)?a4:B.d.I(j*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
f=a8[k]
k=!(i<1)?a4:B.d.I(i*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
e=a8[k]
k=!(h<1)?a4:B.d.I(h*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
d=a8[k]
k=!(g<1)?a4:B.d.I(g*1023+0.5)
if(!(k>=0&&k<r))return A.a(a8,k)
c=a8[k]}if(b7){f=A.Q(f,b6)
e=A.Q(e,b6)
d=A.Q(d,b6)
c=A.Q(c,b6)}if(s){f=A.aj(f,b5)
e=A.aj(e,b5)
d=A.aj(d,b5)
c=A.aj(c,b5)}if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.x(f,a7[p])
q&2&&A.d(a7)
a7[p]=k
k=p+1
if(!(k<a5))return A.a(a7,k)
a7[k]=A.x(e,a7[k])
k=p+2
if(!(k<a5))return A.a(a7,k)
a7[k]=A.x(d,a7[k])
k=p+3
if(!(k<a5))return A.a(a7,k)
a7[k]=A.x(c,a7[k])
p+=4}while(p<b0){a1=b1*b1+b2*b2
a2=!(a1<1)?a4:B.d.I(Math.sqrt(a1)*1023+0.5)
if(!(a2>=0&&a2<r))return A.a(a8,a2)
a3=a8[a2]
if(b7)a3=A.Q(a3,b6)
if(s)a3=A.aj(a3,b5)
if(!(p>=0&&p<a5))return A.a(a7,p)
k=A.x(a3,a7[p])
q&2&&A.d(a7)
a7[p]=k
b1+=b3
b2+=b4;++p}}},
aF(a){var s=A.j(a)+128
return B.b.K(s+B.b.K(s,8),8)},
lH(a,b,c,d,e){var s
switch(e){case 1:s=a*b
break
case 3:s=2*b<=d?2*a*b:c*d-2*(c-a)*(d-b)
break
case 4:s=Math.min(a*d,b*c)
break
case 5:s=Math.max(a*d,b*c)
break
case 8:s=2*a
s=s<=c?s*b:c*d-2*(c-a)*(d-b)
break
case 10:s=Math.abs(a*d-b*c)
break
case 11:s=a*d+b*c-2*a*b
break
default:s=a*d
break}return A.aF(a*(255-d)+b*(255-c)+s)},
bt(a,b,c){var s,r,q,p,o,n,m,l,k,j
if(a===0)return b
if(b===0)return a
s=a>>>24
r=b>>>24
q=a>>>16&255
p=b>>>16&255
o=a>>>8&255
n=b>>>8&255
m=a&255
l=b&255
if(c===16)return(Math.min(255,s+r)<<24|Math.min(255,q+p)<<16|Math.min(255,o+n)<<8|Math.min(255,m+l))>>>0
k=s+r-A.aF(s*r)
j=!0
if(c!==6)if(c!==7)if(c!==9)j=c>=12&&c<=15
if(j)return A.pS(q,o,m,p,n,l,s,r,k,c)
if(c===2)return(k<<24|q+p-A.aF(q*p)<<16|o+n-A.aF(o*n)<<8|m+l-A.aF(m*l))>>>0
return(k<<24|A.lH(q,p,s,r,c)<<16|A.lH(o,n,s,r,c)<<8|A.lH(m,l,s,r,c))>>>0},
pS(a,b,c,d,e,f,g,h,i,j){var s=a/g,r=b/g,q=c/g,p=new A.aL(s,r,q),o=d/h,n=e/h,m=f/h,l=new A.aL(o,n,m)
switch(j){case 12:s=A.it(A.na(p,A.lI(l)),A.fR(l))
break
case 13:s=A.it(A.na(l,A.lI(p)),A.fR(l))
break
case 14:s=A.it(p,A.fR(l))
break
case 15:s=A.it(l,A.fR(p))
break
default:s=new A.aL(A.lG(o,s,j),A.lG(n,r,j),A.lG(m,q,j))
break}r=new A.ir(h,g,i)
q=r.$3(a,d,s.a)
if(typeof q!=="number")return q.bj()
o=r.$3(b,e,s.b)
if(typeof o!=="number")return o.bj()
s=r.$3(c,f,s.c)
if(typeof s!=="number")return A.P(s)
return(i<<24|q<<16|o<<8|s)>>>0},
lG(a,b,c){var s,r
if(c===6){if(a===0)s=0
else s=b===1?1:Math.min(1,a/(1-b))
return s}if(c===7){if(a===1)s=1
else s=b===0?0:1-Math.min(1,(1-a)/b)
return s}if(b<=0.5)return a-(1-2*b)*a*(1-a)
r=a<=0.25?((16*a-12)*a+4)*a:Math.sqrt(a)
return a+(2*b-1)*(r-a)},
fR(a){return 0.3*a.a+0.59*a.b+0.11*a.c},
lI(a){var s=a.a,r=a.b,q=a.c
return Math.max(s,Math.max(r,q))-Math.min(s,Math.min(r,q))},
na(a,b){var s=a.a,r=a.b,q=a.c,p=Math.min(s,Math.min(r,q)),o=A.lI(a)
if(o===0)return B.bm
return new A.aL((s-p)*b/o,(r-p)*b/o,(q-p)*b/o)},
it(a,b){var s=b-A.fR(a),r=a.a,q=a.b,p=a.c,o=new A.iu(s,Math.min(r,Math.min(q,p))+s,b,Math.max(r,Math.max(q,p))+s)
return new A.aL(o.$1(r),o.$1(q),o.$1(p))},
n6(a,b){var s,r,q,p,o,n,m,l,k,j
if(a===0)return b
if(b===0)return a
s=a>>>24
r=b>>>24
q=255-s
p=255-r
o=a>>>16&255
n=b>>>16&255
m=a>>>8&255
l=b>>>8&255
k=a&255
j=b&255
return(s+r-A.aF(s*r)<<24|A.aF(o*p+n*q+o*n)<<16|A.aF(m*p+l*q+m*l)<<8|A.aF(k*p+j*q+k*j))>>>0},
pY(a,b,c,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d
if(a2===0)return
if(a4!=null&&A.tc(a4,b,c,a0,a1.a,a1.b,a2,a3))return
s=a1.a.gt()
r=a1.b*2
if(a3===1){for(q=a.length,p=s.length,o=0,n=0,m=0,l=0;l<r;l+=2){if(!(l<p))return A.a(s,l)
k=s[l]
j=l+1
if(!(j<p))return A.a(s,j)
i=s[j]
h=A.aj(a2,(i&255)+1)
if(h===0)continue
g=((k>>>16&65535)-c)*a0+(k&65535)-b
f=g+(i>>>8)
for(e=g;e<f;++e){if(!(e>=0&&e<q))return A.a(a,e)
d=a[e]
if(h!==o||d!==n){m=A.n6(h,d)
n=d
o=h}a.$flags&2&&A.d(a)
a[e]=m}}return}for(q=a.length,p=s.length,o=0,n=0,m=0,l=0;l<r;l+=2){if(!(l<p))return A.a(s,l)
k=s[l]
j=l+1
if(!(j<p))return A.a(s,j)
i=s[j]
h=A.aj(a2,(i&255)+1)
if(h===0)continue
g=((k>>>16&65535)-c)*a0+(k&65535)-b
f=g+(i>>>8)
for(e=g;e<f;++e){if(!(e>=0&&e<q))return A.a(a,e)
d=a[e]
if(h!==o||d!==n){m=A.bt(h,d,a3)
n=d
o=h}a.$flags&2&&A.d(a)
a[e]=m}}},
nb(a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b
if(b0<=0)return
s=b0<255
r=a1*a2+a0
q=a5*a6+a4
for(p=a9===0,o=a.length,n=a3.length,m=a9===1,l=0,k=0,j=0,i=0,h=0,g=0;g<a8;++g,r+=a2,q+=a6)for(f=0;f<a7;++f){e=q+f
if(!(e>=0&&e<n))return A.a(a3,e)
d=a3[e]
if(d===0)continue
if(s){if(d!==l){k=A.Q(d,b0)
l=d}if(k===0)continue
d=k}e=r+f
if(!(e>=0&&e<o))return A.a(a,e)
c=a[e]
if(c===0){a.$flags&2&&A.d(a)
a[e]=d
continue}if(p){b=A.x(d,c)
a.$flags&2&&A.d(a)
a[e]=b}else{if(d!==j||c!==i){h=m?A.n6(d,c):A.bt(d,c,a9)
i=c
j=d}a.$flags&2&&A.d(a)
a[e]=h}}},
iv:function iv(a,b,c){this.a=a
this.b=b
this.c=c},
ir:function ir(a,b,c){this.a=a
this.b=b
this.c=c},
iu:function iu(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hq(a,b){var s=0,r=A.ki(t.D),q,p,o,n,m,l,k,j
var $async$hq=A.kx(function(c,d){if(c===1)return A.k6(d,r)
for(;;)switch(s){case 0:l=v.G
k=A.G(A.G(A.G(A.G(new l.Blob(A.i([a],t.aA))).stream()).pipeThrough(A.G(new l.DecompressionStream("gzip")))).getReader())
j=new A.iI(A.i([],t.bs))
l=t.eo,p=t.m,o=0
case 3:s=5
return A.cZ(A.ht(A.G(k.read()),p),$async$hq)
case 5:n=d
if(A.az(n.done)){s=4
break}m=l.a(n.value)
if(m==null)m=null
if(m==null||m.length===0){s=3
break}o+=m.length
s=o>b?6:7
break
case 6:s=8
return A.cZ(A.ht(A.G(k.cancel()),t.iD),$async$hq)
case 8:throw A.b(B.as)
case 7:j.k(0,m)
s=3
break
case 4:q=j.l_()
s=1
break
case 1:return A.k7(q,r)}})
return A.k8($async$hq,r)},
t9(){var s,r,q=null,p={},o=new A.j3(new A.dp(q,q,q,q,t.cI))
p.a=!1
p.b=0
p.c=A.lm(q,t.H)
s=A.G(v.G.self)
p=new A.kM(p,new A.kN(p,o),o)
if(typeof p=="function")A.k(A.a0("Attempting to rewrap a JS function.",q))
r=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.qN,p)
r[$.mf()]=p
s.onmessage=r},
kN:function kN(a,b){this.a=a
this.b=b},
kM:function kM(a,b,c){this.a=a
this.b=b
this.c=c},
kL:function kL(a,b,c){this.a=a
this.b=b
this.c=c},
j3:function j3(a){this.a=a},
ok(a){return v.mangledGlobalNames[a]},
o1(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g=c-7
for(s=a.length,r=b,q=0;r<g;){if(!(r>=0&&r<s))return A.a(a,r)
p=a[r]
o=r+1
if(!(o<s))return A.a(a,o)
o=a[o]
n=r+2
if(!(n<s))return A.a(a,n)
n=a[n]
m=r+3
if(!(m<s))return A.a(a,m)
m=a[m]
l=r+4
if(!(l<s))return A.a(a,l)
l=a[l]
k=r+5
if(!(k<s))return A.a(a,k)
k=a[k]
j=r+6
if(!(j<s))return A.a(a,j)
j=a[j]
i=r+7
if(!(i<s))return A.a(a,i)
q=(q|p|o|n|m|l|k|j|a[i])>>>0
r+=8}for(;r<c;r=h){h=r+1
if(!(r>=0&&r<s))return A.a(a,r)
q=(q|a[r])>>>0}return q!==0},
qY(a,b,c){var s,r,q,p,o,n,m,l=c-3
for(s=a.length,r=0;r<l;){q=b+r
if(!(q>=0&&q<s))return A.a(a,q)
p=a[q]
o=q+1
if(!(o<s))return A.a(a,o)
o=a[o]
n=q+2
if(!(n<s))return A.a(a,n)
n=a[n]
m=q+3
if(!(m<s))return A.a(a,m)
if((p|o|n|a[m])>>>0!==0){if(p!==0)return r
if(o!==0)return r+1
if(n!==0)return r+2
return r+3}r+=4}while(r<c){p=b+r
if(!(p>=0&&p<s))return A.a(a,p)
if(a[p]!==0)return r;++r}return c},
qX(a,b,c,d){var s,r,q,p,o,n,m=c-1,l=d+3
for(s=a.length;m>l;){r=b+m
if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=r-1
if(!(p>=0))return A.a(a,p)
p=a[p]
o=r-2
if(!(o>=0))return A.a(a,o)
o=a[o]
n=r-3
if(!(n>=0))return A.a(a,n)
if((q|p|o|a[n])>>>0!==0){if(q!==0)return m
if(p!==0)return m-1
if(o!==0)return m-2
return m-3}m-=4}while(m>d){q=b+m
if(!(q>=0&&q<s))return A.a(a,q)
if(a[q]!==0)return m;--m}return d},
oc(a,b,c,d){var s,r,q,p,o,n,m
if(b<=0||c<=0||d<0||d+b*c>a.length)return new A.bX([!0,0,0,0,0])
for(s=0;s<c;){r=d+s*b
if(A.o1(a,r,r+b))break;++s}if(s===c)return new A.bX([!0,0,0,0,0])
q=c-1
while(q>s){r=d+q*b
if(A.o1(a,r,r+b))break;--q}p=b-1
o=s
n=p
m=0
for(;;){if(!(o<=q)){p=n
break}r=d+o*b
if(n>0)n=A.qY(a,r,n)
if(m<p)m=A.qX(a,r,b,m)
if(n===0&&m===p){p=n
break}++o}return new A.bX([!1,m,q,p,s])},
m9(a,b,c,d,e,f,g,h,i,j){var s,r
for(s=0;s<j;++s){r=e+s*f
B.k.R(d,r,r+i,a,b+(h+s)*c+g)}},
rs(a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4
for(s=a5.length,r=a7.length,q=0;p=q+256,p<=a9;){for(o=0;q<p;q+=8){n=a6+q
m=a8+q
if(!(n>=0&&n<s))return A.a(a5,n)
l=a5[n]
if(!(m>=0&&m<r))return A.a(a7,m)
k=a7[m]
j=n+1
if(!(j<s))return A.a(a5,j)
j=a5[j]
i=m+1
if(!(i<r))return A.a(a7,i)
i=a7[i]
h=n+2
if(!(h<s))return A.a(a5,h)
h=a5[h]
g=m+2
if(!(g<r))return A.a(a7,g)
g=a7[g]
f=n+3
if(!(f<s))return A.a(a5,f)
f=a5[f]
e=m+3
if(!(e<r))return A.a(a7,e)
e=a7[e]
d=n+4
if(!(d<s))return A.a(a5,d)
d=a5[d]
c=m+4
if(!(c<r))return A.a(a7,c)
c=a7[c]
b=n+5
if(!(b<s))return A.a(a5,b)
b=a5[b]
a=m+5
if(!(a<r))return A.a(a7,a)
a=a7[a]
a0=n+6
if(!(a0<s))return A.a(a5,a0)
a0=a5[a0]
a1=m+6
if(!(a1<r))return A.a(a7,a1)
a1=a7[a1]
a2=n+7
if(!(a2<s))return A.a(a5,a2)
a2=a5[a2]
a3=m+7
if(!(a3<r))return A.a(a7,a3)
o=(o|l^k|j^i|h^g|f^e|d^c|b^a|a0^a1|a2^a7[a3])>>>0}if(o!==0)return!1}a4=a9-7
for(o=0;q<a4;){n=a6+q
m=a8+q
if(!(n>=0&&n<s))return A.a(a5,n)
p=a5[n]
if(!(m>=0&&m<r))return A.a(a7,m)
l=a7[m]
k=n+1
if(!(k<s))return A.a(a5,k)
k=a5[k]
j=m+1
if(!(j<r))return A.a(a7,j)
j=a7[j]
i=n+2
if(!(i<s))return A.a(a5,i)
i=a5[i]
h=m+2
if(!(h<r))return A.a(a7,h)
h=a7[h]
g=n+3
if(!(g<s))return A.a(a5,g)
g=a5[g]
f=m+3
if(!(f<r))return A.a(a7,f)
f=a7[f]
e=n+4
if(!(e<s))return A.a(a5,e)
e=a5[e]
d=m+4
if(!(d<r))return A.a(a7,d)
d=a7[d]
c=n+5
if(!(c<s))return A.a(a5,c)
c=a5[c]
b=m+5
if(!(b<r))return A.a(a7,b)
b=a7[b]
a=n+6
if(!(a<s))return A.a(a5,a)
a=a5[a]
a0=m+6
if(!(a0<r))return A.a(a7,a0)
a0=a7[a0]
a1=n+7
if(!(a1<s))return A.a(a5,a1)
a1=a5[a1]
a2=m+7
if(!(a2<r))return A.a(a7,a2)
o=(o|p^l|k^j|i^h|g^f|e^d|c^b|a^a0|a1^a7[a2])>>>0
q+=8}while(q<a9){p=a6+q
if(!(p>=0&&p<s))return A.a(a5,p)
p=a5[p]
l=a8+q
if(!(l>=0&&l<r))return A.a(a7,l)
o=(o|p^a7[l])>>>0;++q}return o===0},
oi(a,b,c,d,e){if(e<=0)return!0
if(b<0||d<0||b+e>a.length||d+e>c.length)return!1
return A.rs(a,b,c,d,e)}},B={}
var w=[A,J,B]
var $={}
A.lr.prototype={}
J.fv.prototype={
M(a,b){return a===b},
ga1(a){return A.en(a)},
C(a){return"Instance of '"+A.fI(a)+"'"},
gad(a){return A.d3(A.lU(this))}}
J.e3.prototype={
C(a){return String(a)},
cX(a,b){return b||a},
ga1(a){return a?519018:218159},
gad(a){return A.d3(t.y)},
$iS:1,
$ip:1}
J.dc.prototype={
M(a,b){return null==b},
C(a){return"null"},
ga1(a){return 0},
$iS:1}
J.e5.prototype={$ia5:1}
J.c6.prototype={
ga1(a){return A.pB(a)},
C(a){return String(a)}}
J.fH.prototype={}
J.dm.prototype={}
J.bF.prototype={
C(a){var s=a[$.om()]
if(s==null)s=a[$.mf()]
if(s==null)return this.i5(a)
return"JavaScript function for "+J.bn(s)},
$icC:1}
J.de.prototype={
ga1(a){return 0},
C(a){return String(a)}}
J.df.prototype={
ga1(a){return 0},
C(a){return String(a)}}
J.t.prototype={
cz(a,b){return new A.bB(a,A.a7(a).i("@<1>").U(b).i("bB<1,2>"))},
k(a,b){A.a7(a).c.a(b)
a.$flags&1&&A.d(a,29)
a.push(b)},
bG(a,b){a.$flags&1&&A.d(a,"removeAt",1)
if(b<0||b>=a.length)throw A.b(A.lD(b,null))
return a.splice(b,1)[0]},
av(a,b){var s
A.a7(a).i("l<1>").a(b)
a.$flags&1&&A.d(a,"addAll",2)
if(Array.isArray(b)){this.ig(a,b)
return}for(s=J.bm(b);s.u();)a.push(s.gB())},
ig(a,b){var s,r
t.B.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.b(A.aI(a))
for(r=0;r<s;++r)a.push(b[r])},
n(a){a.$flags&1&&A.d(a,"clear","clear")
a.length=0},
aQ(a,b){return A.iq(a,b,null,A.a7(a).c)},
aa(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
aC(a,b,c){var s=a.length
if(b>s)throw A.b(A.ac(b,0,s,"start",null))
if(c==null)c=s
else if(c<b||c>s)throw A.b(A.ac(c,b,s,"end",null))
if(b===c)return A.i([],A.a7(a))
return A.i(a.slice(b,c),A.a7(a))},
gZ(a){if(a.length>0)return a[0]
throw A.b(A.af())},
ga3(a){var s=a.length
if(s>0)return a[s-1]
throw A.b(A.af())},
gak(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
return a[0]}if(s===0)throw A.b(A.af())
throw A.b(A.e2())},
R(a,b,c,d,e){var s,r,q,p
A.a7(a).i("l<1>").a(d)
a.$flags&2&&A.d(a,5)
A.b7(b,c,a.length)
s=c-b
if(s===0)return
A.aJ(e,"skipCount")
r=A.m(d)
r=A.fl(J.lh(d.a,e),r.c,r.y[1])
r=A.ah(r,A.m(r).i("l.E"))
r.$flags=1
q=r
if(s>q.length)throw A.b(A.mI())
if(0<b)for(p=s-1;p>=0;--p){if(!(p>=0&&p<q.length))return A.a(q,p)
a[b+p]=q[p]}else for(p=0;p<s;++p){if(!(p>=0&&p<q.length))return A.a(q,p)
a[b+p]=q[p]}},
aw(a,b,c,d){var s
a.$flags&2&&A.d(a,"fillRange")
A.b7(b,c,a.length)
A.a7(a).c.a(d)
for(s=b;s<c;++s)a[s]=d},
b_(a,b){var s,r
A.a7(a).i("p(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.b(A.aI(a))}return!1},
b9(a,b){var s,r
A.a7(a).i("p(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(!b.$1(a[r]))return!1
if(a.length!==s)throw A.b(A.aI(a))}return!0},
bk(a,b){var s,r,q,p,o,n=A.a7(a)
n.i("c(1,1)?").a(b)
a.$flags&2&&A.d(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.r8()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.ai()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.dK(b,2))
if(p>0)this.jr(a,p)},
d_(a){return this.bk(a,null)},
jr(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
ah(a,b){var s
for(s=0;s<a.length;++s)if(J.n(a[s],b))return!0
return!1},
gT(a){return a.length===0},
gac(a){return a.length!==0},
C(a){return A.lo(a,"[","]")},
gG(a){return new J.cz(a,a.length,A.a7(a).i("cz<1>"))},
ga1(a){return A.en(a)},
gl(a){return a.length},
sl(a,b){a.$flags&1&&A.d(a,"set length","change the length of")
if(b<0)throw A.b(A.ac(b,0,null,"newLength",null))
if(b>a.length)A.a7(a).c.a(null)
a.length=b},
h(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.b(A.hs(a,b))
return a[b]},
j(a,b,c){A.a7(a).c.a(c)
a.$flags&2&&A.d(a)
if(!(b>=0&&b<a.length))throw A.b(A.hs(a,b))
a[b]=c},
$iy:1,
$il:1,
$iw:1}
J.fw.prototype={
l5(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.fI(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.hK.prototype={}
J.cz.prototype={
gB(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.a9(q)
throw A.b(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iU:1}
J.dd.prototype={
az(a,b){var s
A.dD(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gec(b)
if(this.gec(a)===s)return 0
if(this.gec(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gec(a){return a===0?1/a<0:a<0},
I(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.b(A.bT(""+a+".toInt()"))},
bz(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.b(A.bT(""+a+".ceil()"))},
b0(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.b(A.bT(""+a+".floor()"))},
V(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.b(A.bT(""+a+".round()"))},
eh(a){if(a<0)return-Math.round(-a)
else return Math.round(a)},
L(a,b,c){if(this.az(b,c)>0)throw A.b(A.hr(b))
if(this.az(a,b)<0)return b
if(this.az(a,c)>0)return c
return a},
C(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
ga1(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
aj(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
if(b<0)return s-b
else return s+b},
a4(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.fY(a,b)},
P(a,b){return(a|0)===a?a/b|0:this.fY(a,b)},
fY(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.b(A.bT("Result of truncating division is "+A.K(s)+": "+A.K(a)+" ~/ "+b))},
bj(a,b){if(b<0)throw A.b(A.hr(b))
return b>31?0:a<<b>>>0},
dA(a,b){return b>31?0:a<<b>>>0},
hZ(a,b){var s
if(b<0)throw A.b(A.hr(b))
if(a>0)s=this.fS(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
K(a,b){var s
if(a>0)s=this.fS(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
fS(a,b){return b>31?0:a>>>b},
ew(a,b){if(b<0)throw A.b(A.hr(b))
return this.fT(a,b)},
fT(a,b){if(b>31)return 0
return a>>>b},
gad(a){return A.d3(t.q)},
$ibD:1,
$ih:1,
$iaA:1}
J.e4.prototype={
bH(a,b){var s=this.bj(1,b-1)
return((a&s-1)>>>0)-((a&s)>>>0)},
gk6(a){var s,r=a<0?-a-1:a,q=r
for(s=32;q>=4294967296;){q=this.P(q,4294967296)
s+=32}return s-Math.clz32(q)},
gad(a){return A.d3(t.S)},
$iS:1,
$ic:1}
J.fx.prototype={
gad(a){return A.d3(t.i)},
$iS:1}
J.cD.prototype={
i1(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
d1(a,b,c){return a.substring(b,A.b7(b,c,a.length))},
i4(a,b){return this.d1(a,b,null)},
l3(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.pf(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.pg(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
aX(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.b(B.am)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
az(a,b){var s
A.E(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
C(a){return a},
ga1(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gad(a){return A.d3(t.N)},
gl(a){return a.length},
h(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.b(A.hs(a,b))
return a[b]},
$iS:1,
$ibD:1,
$ii2:1,
$iu:1}
A.iI.prototype={
k(a,b){t.L.a(b)
B.a.k(this.b,b)
this.a=this.a+b.length},
l_(){var s,r,q,p,o,n,m,l=this,k=l.a
if(k===0)return $.oD()
s=l.b
r=s.length
if(r===1){if(0>=r)return A.a(s,0)
q=s[0]
l.a=0
B.a.n(s)
return q}q=new Uint8Array(k)
for(p=0,o=0;o<s.length;s.length===r||(0,A.a9)(s),++o,p=m){n=s[o]
m=p+n.length
B.o.v(q,p,m,n)}l.a=0
B.a.n(s)
return q},
gl(a){return this.a}}
A.ch.prototype={
gG(a){return new A.dQ(J.bm(this.gaE()),A.m(this).i("dQ<1,2>"))},
gl(a){return J.aa(this.gaE())},
gT(a){return J.cy(this.gaE())},
gac(a){return J.oU(this.gaE())},
aQ(a,b){var s=A.m(this)
return A.fl(J.lh(this.gaE(),b),s.c,s.y[1])},
aa(a,b){return A.m(this).y[1].a(J.hx(this.gaE(),b))},
gZ(a){return A.m(this).y[1].a(J.lf(this.gaE()))},
ga3(a){return A.m(this).y[1].a(J.mw(this.gaE()))},
gak(a){return A.m(this).y[1].a(J.hy(this.gaE()))},
ah(a,b){return J.oS(this.gaE(),b)},
C(a){return J.bn(this.gaE())}}
A.dQ.prototype={
u(){return this.a.u()},
gB(){return this.$ti.y[1].a(this.a.gB())},
$iU:1}
A.cA.prototype={
gaE(){return this.a}}
A.eL.prototype={$iy:1}
A.eI.prototype={
h(a,b){return this.$ti.y[1].a(J.O(this.a,A.j(b)))},
j(a,b,c){var s=this.$ti
J.oM(this.a,b,s.c.a(s.y[1].a(c)))},
sl(a,b){J.oX(this.a,b)},
k(a,b){var s=this.$ti
J.ms(this.a,s.c.a(s.y[1].a(b)))},
bG(a,b){return this.$ti.y[1].a(J.oW(this.a,b))},
R(a,b,c,d,e){var s=this.$ti
J.lg(this.a,b,c,A.fl(s.i("l<2>").a(d),s.y[1],s.c),e)},
v(a,b,c,d){return this.R(0,b,c,d,0)},
$iy:1,
$iw:1}
A.bB.prototype={
cz(a,b){return new A.bB(this.a,this.$ti.i("@<1>").U(b).i("bB<1,2>"))},
gaE(){return this.a}}
A.bC.prototype={
dT(a,b,c){return new A.bC(this.a,this.$ti.i("@<1,2>").U(b).U(c).i("bC<1,2,3,4>"))},
a5(a){return this.a.a5(a)},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
j(a,b,c){var s=this.$ti
s.y[2].a(b)
s.y[3].a(c)
this.a.j(0,s.c.a(b),s.y[1].a(c))},
av(a,b){var s=this.$ti
this.a.av(0,new A.bC(s.i("X<3,4>").a(b),s.i("bC<3,4,1,2>")))},
H(a,b){return this.$ti.i("4?").a(this.a.H(0,b))},
n(a){this.a.n(0)},
aV(a,b){this.a.aV(0,new A.hD(this,this.$ti.i("~(3,4)").a(b)))},
gap(){var s=this.$ti
return A.fl(this.a.gap(),s.c,s.y[2])},
gl(a){var s=this.a
return s.gl(s)},
gT(a){var s=this.a
return s.gT(s)},
gac(a){var s=this.a
return s.gac(s)},
gb8(){return this.a.gb8().ed(0,new A.hC(this),this.$ti.i("ai<3,4>"))},
aO(a,b){this.a.aO(0,new A.hE(this,this.$ti.i("p(3,4)").a(b)))}}
A.hD.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.hC.prototype={
$1(a){var s=this.a.$ti
s.i("ai<1,2>").a(a)
return new A.ai(s.y[2].a(a.a),s.y[3].a(a.b),s.i("ai<3,4>"))},
$S(){return this.a.$ti.i("ai<3,4>(ai<1,2>)")}}
A.hE.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
return this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("p(1,2)")}}
A.bp.prototype={
C(a){return"LateInitializationError: "+this.a}}
A.kP.prototype={
$0(){return A.lm(null,t.H)},
$S:30}
A.ij.prototype={}
A.y.prototype={}
A.an.prototype={
gG(a){var s=this
return new A.bG(s,s.gl(s),A.m(s).i("bG<an.E>"))},
gT(a){return this.gl(this)===0},
gZ(a){if(this.gl(this)===0)throw A.b(A.af())
return this.aa(0,0)},
ga3(a){var s=this
if(s.gl(s)===0)throw A.b(A.af())
return s.aa(0,s.gl(s)-1)},
gak(a){var s=this
if(s.gl(s)===0)throw A.b(A.af())
if(s.gl(s)>1)throw A.b(A.e2())
return s.aa(0,0)},
ah(a,b){var s,r=this,q=r.gl(r)
for(s=0;s<q;++s){if(J.n(r.aa(0,s),b))return!0
if(q!==r.gl(r))throw A.b(A.aI(r))}return!1},
ed(a,b,c){var s=A.m(this)
return new A.au(this,s.U(c).i("1(an.E)").a(b),s.i("@<an.E>").U(c).i("au<1,2>"))},
aQ(a,b){return A.iq(this,b,null,A.m(this).i("an.E"))}}
A.cM.prototype={
i8(a,b,c,d){var s,r=this.b
A.aJ(r,"start")
s=this.c
if(s!=null){A.aJ(s,"end")
if(r>s)throw A.b(A.ac(r,0,s,"start",null))}},
giF(){var s=J.aa(this.a),r=this.c
if(r==null||r>s)return s
return r},
gjD(){var s=J.aa(this.a),r=this.b
if(r>s)return s
return r},
gl(a){var s,r=J.aa(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
aa(a,b){var s=this,r=s.gjD()+b
if(b<0||r>=s.giF())throw A.b(A.hJ(b,s.gl(0),s,"index"))
return J.hx(s.a,r)},
aQ(a,b){var s,r,q=this
A.aJ(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.dV(q.$ti.i("dV<1>"))
return A.iq(q.a,s,r,q.$ti.c)},
ej(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.A(n),l=m.gl(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.lq(0,n):J.lp(0,n)}r=A.aY(s,m.aa(n,o),b,p.$ti.c)
for(q=1;q<s;++q){B.a.j(r,q,m.aa(n,o+q))
if(m.gl(n)<l)throw A.b(A.aI(p))}return r}}
A.bG.prototype={
gB(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=J.A(q),o=p.gl(q)
if(r.b!==o)throw A.b(A.aI(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.aa(q,s);++r.c
return!0},
$iU:1}
A.cH.prototype={
gG(a){return new A.e8(J.bm(this.a),this.b,A.m(this).i("e8<1,2>"))},
gl(a){return J.aa(this.a)},
gT(a){return J.cy(this.a)},
gZ(a){return this.b.$1(J.lf(this.a))},
ga3(a){return this.b.$1(J.mw(this.a))},
gak(a){return this.b.$1(J.hy(this.a))},
aa(a,b){return this.b.$1(J.hx(this.a,b))}}
A.dU.prototype={$iy:1}
A.e8.prototype={
u(){var s=this,r=s.b
if(r.u()){s.a=s.c.$1(r.gB())
return!0}s.a=null
return!1},
gB(){var s=this.a
return s==null?this.$ti.y[1].a(s):s},
$iU:1}
A.au.prototype={
gl(a){return J.aa(this.a)},
aa(a,b){return this.b.$1(J.hx(this.a,b))}}
A.eB.prototype={
gG(a){return new A.eC(J.bm(this.a),this.b,this.$ti.i("eC<1>"))}}
A.eC.prototype={
u(){var s,r
for(s=this.a,r=this.b;s.u();)if(r.$1(s.gB()))return!0
return!1},
gB(){return this.a.gB()},
$iU:1}
A.bN.prototype={
aQ(a,b){A.hz(b,"count",t.S)
A.aJ(b,"count")
return new A.bN(this.a,this.b+b,A.m(this).i("bN<1>"))},
gG(a){var s=this.a
return new A.eu(s.gG(s),this.b,A.m(this).i("eu<1>"))}}
A.d9.prototype={
gl(a){var s=this.a,r=s.gl(s)-this.b
if(r>=0)return r
return 0},
aQ(a,b){A.hz(b,"count",t.S)
A.aJ(b,"count")
return new A.d9(this.a,this.b+b,this.$ti)},
$iy:1}
A.eu.prototype={
u(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.u()
this.b=0
return s.u()},
gB(){return this.a.gB()},
$iU:1}
A.dV.prototype={
gG(a){return B.af},
gT(a){return!0},
gl(a){return 0},
gZ(a){throw A.b(A.af())},
ga3(a){throw A.b(A.af())},
gak(a){throw A.b(A.af())},
aa(a,b){throw A.b(A.ac(b,0,0,"index",null))},
ah(a,b){return!1},
aQ(a,b){A.aJ(b,"count")
return this},
ej(a,b){var s=this.$ti.c
return b?J.lq(0,s):J.lp(0,s)}}
A.dW.prototype={
u(){return!1},
gB(){throw A.b(A.af())},
$iU:1}
A.eD.prototype={
gG(a){return new A.eE(J.bm(this.a),this.$ti.i("eE<1>"))}}
A.eE.prototype={
u(){var s,r
for(s=this.a,r=this.$ti.c;s.u();)if(r.b(s.gB()))return!0
return!1},
gB(){return this.$ti.c.a(this.a.gB())},
$iU:1}
A.a1.prototype={
dK(a,b){return A.k(A.bT("Cannot "+b+" a fixed-length list"))},
sl(a,b){this.dK(a,"change the length of")},
k(a,b){A.aO(a).i("a1.E").a(b)
return this.dK(a,"add to")},
bG(a,b){return this.dK(a,"remove from")}}
A.ff.prototype={}
A.eS.prototype={$r:"+(1)",$s:1}
A.eT.prototype={$r:"+contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width(1,2,3,4,5,6,7,8,9,10)",$s:25}
A.eU.prototype={$r:"+contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(1,2,3,4,5,6,7,8,9,10,11,12)",$s:26}
A.eV.prototype={$r:"+entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes(1,2,3,4,5,6,7,8,9,10,11,12,13)",$s:27}
A.C.prototype={$r:"+(1,2)",$s:2}
A.cl.prototype={$r:"+compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24)",$s:28}
A.du.prototype={$r:"+calls,copiedBytes(1,2)",$s:3}
A.eW.prototype={$r:"+lastTouch,requiredFrames(1,2)",$s:5}
A.aL.prototype={$r:"+(1,2,3)",$s:6}
A.eX.prototype={$r:"+contentKey,requestId(1,2,3)",$s:7}
A.dv.prototype={$r:"+entryKey,workerRamBytes(1,2,3)",$s:8}
A.eY.prototype={$r:"+fpHi,fpLo,writtenWords(1,2,3)",$s:11}
A.cm.prototype={$r:"+message,requestId(1,2,3)",$s:9}
A.dw.prototype={$r:"+requestId,workerRamBytes(1,2,3)",$s:10}
A.cn.prototype={$r:"+(1,2,3,4)",$s:12}
A.dx.prototype={$r:"+aliased,entryDiskBytes,fpHi,fpLo(1,2,3,4)",$s:14}
A.eZ.prototype={$r:"+bytes,contentKey,options(1,2,3,4)",$s:13}
A.f_.prototype={$r:"+height,width,x,y(1,2,3,4)",$s:15}
A.dy.prototype={$r:"+originalRgb,path,property,slot(1,2,3,4)",$s:16}
A.dz.prototype={$r:"+(1,2,3,4,5)",$s:17}
A.dA.prototype={$r:"+compressedBytes,crc31,entryDiskBytes,fpHi,fpLo(1,2,3,4,5)",$s:19}
A.f0.prototype={$r:"+deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes(1,2,3,4,5)",$s:18}
A.bX.prototype={$r:"+isEmpty,maxX,maxY,minX,minY(1,2,3,4,5)",$s:20}
A.f1.prototype={$r:"+(1,2,3,4,5,6)",$s:21}
A.f2.prototype={$r:"+bytes,contentKey,options,sourceId,theme(1,2,3,4,5,6)",$s:22}
A.co.prototype={$r:"+compressedCount,frameIndex,presented,renderMicros,requestId,vectorCount(1,2,3,4,5,6,7)",$s:23}
A.cp.prototype={$r:"+bytes,codec,fpHi,fpLo,maxX,maxY,minX,minY,words(1,2,3,4,5,6,7,8,9)",$s:24}
A.dR.prototype={
dT(a,b,c){var s=A.m(this)
return A.mR(this,s.c,s.y[1],b,c)},
gT(a){return this.gl(this)===0},
gac(a){return this.gl(this)!==0},
C(a){return A.lw(this)},
j(a,b,c){var s=A.m(this)
s.c.a(b)
s.y[1].a(c)
A.fq()},
H(a,b){A.fq()},
n(a){A.fq()},
av(a,b){A.m(this).i("X<1,2>").a(b)
A.fq()},
gb8(){return new A.dB(this.kn(),A.m(this).i("dB<ai<1,2>>"))},
kn(){var s=this
return function(){var r=0,q=1,p=[],o,n,m,l,k
return function $async$gb8(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gap(),o=o.gG(o),n=A.m(s),m=n.y[1],n=n.i("ai<1,2>")
case 2:if(!o.u()){r=3
break}l=o.gB()
k=s.h(0,l)
r=4
return a.b=new A.ai(l,k==null?m.a(k):k,n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
aO(a,b){A.m(this).i("p(1,2)").a(b)
A.fq()},
$iX:1}
A.cB.prototype={
gl(a){return this.b.length},
gfg(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
a5(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.a5(b))return null
return this.b[this.a[b]]},
aV(a,b){var s,r,q,p
this.$ti.i("~(1,2)").a(b)
s=this.gfg()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])},
gap(){return new A.eM(this.gfg(),this.$ti.i("eM<1>"))}}
A.eM.prototype={
gl(a){return this.a.length},
gT(a){return 0===this.a.length},
gac(a){return 0!==this.a.length},
gG(a){var s=this.a
return new A.cU(s,s.length,this.$ti.i("cU<1>"))}}
A.cU.prototype={
gB(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0},
$iU:1}
A.dS.prototype={
k(a,b){A.m(this).c.a(b)
A.p6()}}
A.T.prototype={
gl(a){return this.b},
gT(a){return this.b===0},
gac(a){return this.b!==0},
gG(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.cU(s,s.length,r.$ti.i("cU<1>"))},
ah(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.i4.prototype={
$0(){return B.d.b0(1000*this.a.now())},
$S:1}
A.et.prototype={}
A.iw.prototype={
aW(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.el.prototype={
C(a){return"Null check operator used on a null value"}}
A.fz.prototype={
C(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.fU.prototype={
C(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.i1.prototype={
C(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.dX.prototype={}
A.f5.prototype={
C(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$ib9:1}
A.c4.prototype={
C(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.ol(r==null?"unknown":r)+"'"},
$icC:1,
gl7(){return this},
$C:"$1",
$R:1,
$D:null}
A.fm.prototype={$C:"$0",$R:0}
A.fn.prototype={$C:"$2",$R:2}
A.fS.prototype={}
A.fP.prototype={
C(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.ol(s)+"'"}}
A.d8.prototype={
M(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.d8))return!1
return this.$_target===b.$_target&&this.a===b.a},
ga1(a){return(A.ct(this.a)^A.en(this.$_target))>>>0},
C(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.fI(this.a)+"'")}}
A.fN.prototype={
C(a){return"RuntimeError: "+this.a}}
A.hk.prototype={
C(a){return"Assertion failed: Reached dead code"}}
A.b4.prototype={
gl(a){return this.a},
gT(a){return this.a===0},
gac(a){return this.a!==0},
gap(){return new A.ag(this,A.m(this).i("ag<1>"))},
gb8(){return new A.aR(this,A.m(this).i("aR<1,2>"))},
a5(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.kB(a)},
kB(a){var s=this.d
if(s==null)return!1
return this.c2(this.f6(s,a),a)>=0},
av(a,b){A.m(this).i("X<1,2>").a(b).aV(0,new A.hL(this))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.kC(b)},
kC(a){var s,r,q=this.d
if(q==null)return null
s=this.f6(q,a)
r=this.c2(s,a)
if(r<0)return null
return s[r].b},
j(a,b,c){var s,r,q=this,p=A.m(q)
p.c.a(b)
p.y[1].a(c)
if(typeof b=="string"){s=q.b
q.eB(s==null?q.b=q.dn():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.eB(r==null?q.c=q.dn():r,b,c)}else q.kE(b,c)},
kE(a,b){var s,r,q,p,o=this,n=A.m(o)
n.c.a(a)
n.y[1].a(b)
s=o.d
if(s==null)s=o.d=o.dn()
r=o.cU(a)
q=s[r]
if(q==null)s[r]=[o.dq(a,b)]
else{p=o.c2(q,a)
if(p>=0)q[p].b=b
else q.push(o.dq(a,b))}},
kO(a,b){var s,r,q=this,p=A.m(q)
p.c.a(a)
p.i("2()").a(b)
if(q.a5(a)){s=q.h(0,a)
return s==null?p.y[1].a(s):s}r=b.$0()
q.j(0,a,r)
return r},
H(a,b){var s=this
if(typeof b=="string")return s.fM(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.fM(s.c,b)
else return s.kD(b)},
kD(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.cU(a)
r=n[s]
q=o.c2(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.h2(p)
if(r.length===0)delete n[s]
return p.b},
n(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.d2()}},
aV(a,b){var s,r,q=this
A.m(q).i("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.b(A.aI(q))
s=s.c}},
eB(a,b,c){var s,r=A.m(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.dq(b,c)
else s.b=c},
fM(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.h2(s)
delete a[b]
return s.b},
d2(){this.r=this.r+1&1073741823},
dq(a,b){var s=this,r=A.m(s),q=new A.hP(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.d2()
return q},
h2(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.d2()},
cU(a){return J.a4(a)&1073741823},
f6(a,b){return a[this.cU(b)]},
c2(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.n(a[r].a,b))return r
return-1},
C(a){return A.lw(this)},
dn(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ilu:1}
A.hL.prototype={
$2(a,b){var s=this.a,r=A.m(s)
s.j(0,r.c.a(a),r.y[1].a(b))},
$S(){return A.m(this.a).i("~(1,2)")}}
A.hP.prototype={}
A.ag.prototype={
gl(a){return this.a.a},
gT(a){return this.a.a===0},
gG(a){var s=this.a
return new A.e7(s,s.r,s.e,this.$ti.i("e7<1>"))},
ah(a,b){return this.a.a5(b)}}
A.e7.prototype={
gB(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aI(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iU:1}
A.cF.prototype={
gl(a){return this.a.a},
gT(a){return this.a.a===0},
gG(a){var s=this.a
return new A.ab(s,s.r,s.e,this.$ti.i("ab<1>"))}}
A.ab.prototype={
gB(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aI(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}},
$iU:1}
A.aR.prototype={
gl(a){return this.a.a},
gT(a){return this.a.a===0},
gG(a){var s=this.a
return new A.e6(s,s.r,s.e,this.$ti.i("e6<1,2>"))}}
A.e6.prototype={
gB(){var s=this.d
s.toString
return s},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.aI(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.ai(s.a,s.b,r.$ti.i("ai<1,2>"))
r.c=s.c
return!0}},
$iU:1}
A.Z.prototype={
cU(a){return A.ct(a)&1073741823},
c2(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.kG.prototype={
$1(a){return this.a(a)},
$S:54}
A.kH.prototype={
$2(a,b){return this.a(a,b)},
$S:36}
A.kI.prototype={
$1(a){return this.a(A.E(a))},
$S:39}
A.N.prototype={
C(a){return this.h0(!1)},
h0(a){var s,r,q,p,o,n=this.iO(),m=this.bO(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return A.a(m,q)
o=m[q]
l=a?l+A.mW(o):l+A.K(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
iO(){var s,r=this.$s
while($.jN.length<=r)B.a.k($.jN,null)
s=$.jN[r]
if(s==null){s=this.iy()
B.a.j($.jN,r,s)}return s},
iy(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=A.i(new Array(l),t.G)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
B.a.j(k,q,r[s])}}return A.cG(k,t.K)}}
A.ck.prototype={
bO(){return[this.a,this.b]},
M(a,b){if(b==null)return!1
return b instanceof A.ck&&this.$s===b.$s&&J.n(this.a,b.a)&&J.n(this.b,b.b)},
ga1(a){return A.cJ(this.$s,this.a,this.b,B.i,B.i,B.i)}}
A.dt.prototype={
bO(){return[this.a]},
M(a,b){if(b==null)return!1
return b instanceof A.dt&&this.$s===b.$s&&J.n(this.a,b.a)},
ga1(a){return A.cJ(this.$s,this.a,B.i,B.i,B.i,B.i)}}
A.be.prototype={
bO(){return[this.a,this.b,this.c]},
M(a,b){var s=this
if(b==null)return!1
return b instanceof A.be&&s.$s===b.$s&&J.n(s.a,b.a)&&J.n(s.b,b.b)&&J.n(s.c,b.c)},
ga1(a){var s=this
return A.cJ(s.$s,s.a,s.b,s.c,B.i,B.i)}}
A.ad.prototype={
bO(){return this.a},
M(a,b){if(b==null)return!1
return b instanceof A.ad&&this.$s===b.$s&&A.qr(this.a,b.a)},
ga1(a){return A.cJ(this.$s,A.em(this.a),B.i,B.i,B.i,B.i)}}
A.fy.prototype={
C(a){return"RegExp/"+this.a+"/"+this.b.flags},
gj6(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.mM(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
hB(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eN(s)},
jZ(a,b,c){var s=b.length
if(c>s)throw A.b(A.ac(c,0,s,null,null))
return new A.fW(this,b,c)},
h9(a,b){return this.jZ(0,b,0)},
iM(a,b){var s,r=this.gj6()
if(r==null)r=A.c1(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.eN(s)},
$ii2:1,
$ipE:1}
A.eN.prototype={
h(a,b){var s
A.j(b)
s=this.b
if(!(b>=0&&b<s.length))return A.a(s,b)
return s[b]},
$ifJ:1}
A.fW.prototype={
gG(a){return new A.dn(this.a,this.b,this.c)}}
A.dn.prototype={
gB(){var s=this.d
return s==null?t.I.a(s):s},
u(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.iM(l,s)
if(p!=null){m.d=p
s=p.b
o=s.index
n=o+s[0].length
if(o===n){s=!1
if(q.b.unicode){q=m.c
o=q+1
if(o<r){if(!(q>=0&&q<r))return A.a(l,q)
q=l.charCodeAt(q)
if(q>=55296&&q<=56319){if(!(o>=0))return A.a(l,o)
s=l.charCodeAt(o)
s=s>=56320&&s<=57343}}}n=(s?n+1:n)+1}m.c=n
return!0}}m.b=m.d=null
return!1},
$iU:1}
A.iJ.prototype={
a0(){var s=this.b
if(s===this)throw A.b(new A.bp("Local '' has not been initialized."))
return s},
se5(a){if(this.b!==this)throw A.b(new A.bp("Local '' has already been initialized."))
this.b=a}}
A.c8.prototype={
gad(a){return B.bM},
hk(a,b,c){A.bw(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
cw(a,b,c){A.bw(a,b,c)
if(c==null)c=B.b.P(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
hj(a){return this.cw(a,0,null)},
hh(a,b,c){A.bw(a,b,c)
if(c==null)c=B.b.P(a.byteLength-b,4)
return new Float32Array(a,b,c)},
k_(a,b,c){A.bw(a,b,c)
c=B.b.P(a.byteLength-b,8)
return new Float64Array(a,b,c)},
hi(a){return this.k_(a,0,null)},
hg(a,b,c){A.bw(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
$iS:1,
$ic8:1}
A.dh.prototype={$idh:1}
A.eg.prototype={
gb6(a){if(((a.$flags|0)&2)!==0)return new A.k1(a.buffer)
else return a.buffer},
j2(a,b,c,d){var s=A.ac(b,0,c,d,null)
throw A.b(s)},
eG(a,b,c,d){if(b>>>0!==b||b>c)this.j2(a,b,c,d)},
$ia6:1}
A.k1.prototype={
hk(a,b,c){var s=A.lA(this.a,b,c)
s.$flags=3
return s},
cw(a,b,c){var s=A.lz(this.a,b,c)
s.$flags=3
return s},
hj(a){return this.cw(0,0,null)},
hh(a,b,c){var s=A.hX(this.a,b,c)
s.$flags=3
return s},
hi(a){var s=A.pv(this.a,0,null)
s.$flags=3
return s},
hg(a,b,c){var s=A.ps(this.a,b,c)
s.$flags=3
return s}}
A.e9.prototype={
gad(a){return B.bN},
eu(a,b,c,d){throw A.b(A.bT("Uint64 accessor not supported by dart2js."))},
$iS:1,
$ili:1}
A.av.prototype={
gl(a){return a.length},
fR(a,b,c,d,e){var s,r,q=a.length
this.eG(a,b,q,"start")
this.eG(a,c,q,"end")
if(b>c)throw A.b(A.ac(b,0,c,null,null))
s=c-b
if(e<0)throw A.b(A.a0(e,null))
r=d.length
if(r-e<s)throw A.b(A.as("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$iaQ:1}
A.c9.prototype={
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
j(a,b,c){A.R(c)
a.$flags&2&&A.d(a)
A.c2(b,a,a.length)
a[b]=c},
R(a,b,c,d,e){t.id.a(d)
a.$flags&2&&A.d(a,5)
if(t.dQ.b(d)){this.fR(a,b,c,d,e)
return}this.eA(a,b,c,d,e)},
v(a,b,c,d){return this.R(a,b,c,d,0)},
$iy:1,
$il:1,
$iw:1}
A.aS.prototype={
j(a,b,c){A.j(c)
a.$flags&2&&A.d(a)
A.c2(b,a,a.length)
a[b]=c},
R(a,b,c,d,e){t.fm.a(d)
a.$flags&2&&A.d(a,5)
if(t.aj.b(d)){this.fR(a,b,c,d,e)
return}this.eA(a,b,c,d,e)},
v(a,b,c,d){return this.R(a,b,c,d,0)},
$iy:1,
$il:1,
$iw:1}
A.dj.prototype={
gad(a){return B.bO},
aC(a,b,c){return new Float32Array(a.subarray(b,A.hn(b,c,a.length)))},
$iS:1,
$idj:1,
$ib3:1}
A.ec.prototype={
gad(a){return B.bP},
aC(a,b,c){return new Float64Array(a.subarray(b,A.hn(b,c,a.length)))},
$iS:1,
$idb:1}
A.fF.prototype={
gad(a){return B.bQ},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
$iS:1}
A.ed.prototype={
gad(a){return B.bR},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
aC(a,b,c){return new Int32Array(a.subarray(b,A.hn(b,c,a.length)))},
$iS:1,
$ie1:1}
A.ef.prototype={
gad(a){return B.bS},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
$iS:1,
$iln:1}
A.eh.prototype={
gad(a){return B.bU},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
$iS:1,
$ilK:1}
A.ei.prototype={
gad(a){return B.bV},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
$iS:1,
$icg:1}
A.ek.prototype={
gad(a){return B.bW},
gl(a){return a.length},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
$iS:1}
A.bK.prototype={
gad(a){return B.bX},
gl(a){return a.length},
h(a,b){A.j(b)
A.c2(b,a,a.length)
return a[b]},
$iS:1,
$ibK:1,
$ibS:1}
A.eO.prototype={}
A.eP.prototype={}
A.eQ.prototype={}
A.eR.prototype={}
A.b8.prototype={
i(a){return A.fe(v.typeUniverse,this,a)},
U(a){return A.nB(v.typeUniverse,this,a)}}
A.h6.prototype={}
A.k_.prototype={
C(a){return A.aG(this.a,null)}}
A.h4.prototype={
C(a){return this.a}}
A.dC.prototype={$ibQ:1}
A.iD.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:11}
A.iC.prototype={
$1(a){var s,r
this.a.a=t.O.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:31}
A.iE.prototype={
$0(){this.a.$0()},
$S:5}
A.iF.prototype={
$0(){this.a.$0()},
$S:5}
A.jX.prototype={
ib(a,b){if(self.setTimeout!=null)self.setTimeout(A.dK(new A.jY(this,b),0),a)
else throw A.b(A.bT("`setTimeout()` not found."))}}
A.jY.prototype={
$0(){this.b.$0()},
$S:0}
A.fX.prototype={}
A.k9.prototype={
$1(a){return this.a.$2(0,a)},
$S:6}
A.ka.prototype={
$2(a,b){this.a.$2(1,new A.dX(a,t.l.a(b)))},
$S:59}
A.ky.prototype={
$2(a,b){this.a(A.j(a),b)},
$S:28}
A.f9.prototype={
gB(){var s=this.b
return s==null?this.$ti.c.a(s):s},
jw(a,b){var s,r,q
a=a
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
u(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.u()){o.b=s.gB()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.jw(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.nt
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.nt
throw n
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=1
continue}throw A.b(A.as("sync*"))}return!1},
l9(a){var s,r,q=this
if(a instanceof A.dB){s=a.a()
r=q.e
if(r==null)r=q.e=[]
B.a.k(r,q.a)
q.a=s
return 2}else{q.d=J.bm(a)
return 2}},
$iU:1}
A.dB.prototype={
gG(a){return new A.f9(this.a(),this.$ti.i("f9<1>"))}}
A.aX.prototype={
C(a){return A.K(this.a)},
$iW:1,
gc7(){return this.b}}
A.h0.prototype={
hr(a){var s=this.a
if((s.a&30)!==0)throw A.b(A.as("Future already completed"))
s.d4(A.r7(a,null))}}
A.eG.prototype={}
A.bV.prototype={
kK(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.cr(s,t.iW.a(this.d),a.a,t.y,t.K)},
ky(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.U.b(q))p=l.jx(l,q,m,a.b,o,n,t.l)
else p=l.cr(l,t.w.a(q),m,o,n)
try{o=r.$ti.i("2/").a(p)
return o}catch(s){if(t.do.b(A.aB(s))){if((r.c&1)!==0)throw A.b(A.a0("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.b(A.a0("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.Y.prototype={
ei(a,b,c){var s,r,q,p=this.$ti
p.U(c).i("1/(2)").a(a)
s=$.a_
if(s===B.n){if(b!=null&&!t.U.b(b)&&!t.w.b(b))throw A.b(A.fj(b,"onError",u.c))}else{r=p.c
a=s.cp(s,c.i("@<0/>").U(r).i("1(2)").a(a),c.i("0/"),r)
if(b!=null)b=A.rw(b,s)}q=new A.Y(s,c.i("Y<0>"))
r=b==null?1:3
this.c8(new A.bV(q,r,a,b,p.i("@<1>").U(c).i("bV<1,2>")))
return q},
l0(a,b){return this.ei(a,null,b)},
fZ(a,b,c){var s,r=this.$ti
r.U(c).i("1/(2)").a(a)
s=new A.Y($.a_,c.i("Y<0>"))
this.c8(new A.bV(s,19,a,b,r.i("@<1>").U(c).i("bV<1,2>")))
return s},
hO(a){var s,r,q
t.mY.a(a)
s=this.$ti
r=$.a_
q=new A.Y(r,s)
if(r!==B.n)a=r.co(r,a,t.z)
this.c8(new A.bV(q,8,a,null,s.i("bV<1,1>")))
return q},
jy(a){this.a=this.a&1|16
this.c=a},
c9(a){this.a=a.a&30|this.a&1
this.c=a.c},
c8(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.c8(a)
return}r.c9(s)}q=r.b
q.bS(q,new A.jn(r,a))}},
fD(a){var s,r,q,p,o,n,m=this,l={}
l.a=a
if(a==null)return
s=m.a
if(s<=3){r=t.F.a(m.c)
m.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){n=t._.a(m.c)
if((n.a&24)===0){n.fD(a)
return}m.c9(n)}l.a=m.cq(a)
s=m.b
s.bS(s,new A.jr(l,m))}},
bR(){var s=t.F.a(this.c)
this.c=null
return this.cq(s)},
cq(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
eS(a){var s,r=this
r.$ti.c.a(a)
s=r.bR()
r.a=8
r.c=a
A.cT(r,s)},
ix(a){var s=this.bR()
this.c9(a)
A.cT(this,s)},
ca(a){var s=this.bR()
this.jy(a)
A.cT(this,s)},
iw(a,b){A.c1(a)
t.l.a(b)
this.ca(new A.aX(a,b))},
d3(a){var s=this.$ti
s.i("1/").a(a)
if(s.i("aD<1>").b(a)){this.eF(a)
return}this.ii(a)},
ii(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.bS(s,new A.jp(r,a))},
eF(a){A.lM(this.$ti.i("aD<1>").a(a),this,!1)
return},
d4(a){var s
this.a^=2
s=this.b
s.bS(s,new A.jo(this,a))},
$iaD:1}
A.jn.prototype={
$0(){A.cT(this.a,this.b)},
$S:0}
A.jr.prototype={
$0(){A.cT(this.b,this.a.a)},
$S:0}
A.jq.prototype={
$0(){A.lM(this.a.a,this.b,!0)},
$S:0}
A.jp.prototype={
$0(){this.a.eS(this.b)},
$S:0}
A.jo.prototype={
$0(){this.a.ca(this.b)},
$S:0}
A.ju.prototype={
$0(){var s,r,q,p,o,n,m,l=this,k=null
try{q=l.a.a
p=q.b.b
k=p.cs(p,t.mY.a(q.d),t.z)}catch(o){s=A.aB(o)
r=A.d4(o)
if(l.c&&t.v.a(l.b.a.c).a===s){q=l.a
q.c=t.v.a(l.b.a.c)}else{q=l.a
q.c=new A.aX(s,r)}q.b=!0
return}if(k instanceof A.Y&&(k.a&24)!==0){if((k.a&16)!==0){q=l.a
q.c=t.v.a(k.c)
q.b=!0}return}if(k instanceof A.Y){n=l.b.a
m=new A.Y(n.b,n.$ti)
k.ei(new A.jv(m,n),new A.jw(m),t.H)
q=l.a
q.c=m
q.b=!1}},
$S:0}
A.jv.prototype={
$1(a){this.a.ix(this.b)},
$S:11}
A.jw.prototype={
$2(a,b){A.c1(a)
t.l.a(b)
this.a.ca(new A.aX(a,b))},
$S:33}
A.jt.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.cr(l,o.i("2/(1)").a(p.d),m,o.i("2/"),n)}catch(k){s=A.aB(k)
r=A.d4(k)
q=this.a
q.c=new A.aX(s,r)
q.b=!0}},
$S:0}
A.js.prototype={
$0(){var s,r,q,p,o,n,m=this
try{s=t.v.a(m.a.a.c)
p=m.b
if(p.a.kK(s)&&p.a.e!=null){p.c=p.a.ky(s)
p.b=!1}}catch(o){r=A.aB(o)
q=A.d4(o)
p=t.v.a(m.a.a.c)
if(p.a===r){n=m.b
n.c=p
p=n}else{p=m.b
p.c=new A.aX(r,q)}p.b=!0}},
$S:0}
A.fY.prototype={}
A.ew.prototype={
gl(a){var s={},r=new A.Y($.a_,t.hy)
s.a=0
this.hH(new A.im(s,this),!0,new A.io(s,r),r.giv())
return r}}
A.im.prototype={
$1(a){this.b.$ti.c.a(a);++this.a.a},
$S(){return this.b.$ti.i("~(1)")}}
A.io.prototype={
$0(){var s=this.b,r=s.$ti,q=r.i("1/").a(this.a.a),p=s.bR()
r.c.a(q)
s.a=8
s.c=q
A.cT(s,p)},
$S:0}
A.f6.prototype={
gje(){var s,r=this
if((r.b&8)===0)return A.m(r).i("bc<1>?").a(r.a)
s=A.m(r)
return s.i("bc<1>?").a(s.i("f7<1>").a(r.a).gdM())},
eZ(){var s,r,q=this
if((q.b&8)===0){s=q.a
if(s==null)s=q.a=new A.bc(A.m(q).i("bc<1>"))
return A.m(q).i("bc<1>").a(s)}r=A.m(q)
s=r.i("f7<1>").a(q.a).gdM()
return r.i("bc<1>").a(s)},
gfX(){var s=this.a
if((this.b&8)!==0)s=t.gL.a(s).gdM()
return A.m(this).i("dr<1>").a(s)},
eD(){if((this.b&4)!==0)return new A.bO("Cannot add event after closing")
return new A.bO("Cannot add event while adding a stream")},
eY(){var s=this.c
if(s==null)s=this.c=(this.b&2)!==0?$.mg():new A.Y($.a_,t.cU)
return s},
k(a,b){var s,r=this,q=A.m(r)
q.c.a(b)
s=r.b
if(s>=4)throw A.b(r.eD())
if((s&1)!==0)r.dw(b)
else if((s&3)===0)r.eZ().k(0,new A.cO(b,q.i("cO<1>")))},
dW(){var s=this,r=s.b
if((r&4)!==0)return s.eY()
if(r>=4)throw A.b(s.eD())
r=s.b=r|4
if((r&1)!==0)s.dz()
else if((r&3)===0)s.eZ().k(0,B.Z)
return s.eY()},
jH(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=this,h=A.m(i)
h.i("~(1)?").a(a)
t.jE.a(c)
if((i.b&3)!==0)throw A.b(A.as("Stream has already been listened to."))
s=h.c
r=$.a_
q=d?1:0
p=b!=null?32:0
o=t.H
s=r.cp(r,t.bm.U(s).i("1(2)").a(a),o,s)
A.qa(r,b)
n=c==null?A.rL():c
m=t.O
l=new A.dr(i,s,r.co(r,m.a(n),o),r,q|p,h.i("dr<1>"))
k=i.gje()
if(((i.b|=1)&8)!==0){j=h.i("f7<1>").a(i.a)
j.sdM(l)
j.kX()}else i.a=l
l.jz(k)
h=m.a(new A.jV(i))
s=l.e
l.e=s|64
h.$0()
l.e&=4294967231
l.eH((s&4)!==0)
return l},
jl(a){var s,r,q=this,p=A.m(q)
p.i("fQ<1>").a(a)
s=null
if((q.b&8)!==0)s=p.i("f7<1>").a(q.a).la()
q.a=null
q.b=q.b&4294967286|2
r=q.r
new A.jU(q).$0()
return s},
$in3:1,
$inr:1,
$icR:1}
A.jV.prototype={
$0(){A.m1(this.a.d)},
$S:0}
A.jU.prototype={
$0(){var s=this.a.c
if(s!=null&&(s.a&30)===0)s.d3(null)},
$S:0}
A.fZ.prototype={
dw(a){var s=this.$ti
s.c.a(a)
this.gfX().eC(new A.cO(a,s.i("cO<1>")))},
dz(){this.gfX().eC(B.Z)}}
A.dp.prototype={}
A.dq.prototype={
ga1(a){return(A.en(this.a)^892482866)>>>0},
M(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.dq&&b.a===this.a}}
A.dr.prototype={
fl(){return this.w.jl(this)},
fm(){var s=this.w,r=A.m(s)
r.i("fQ<1>").a(this)
if((s.b&8)!==0)r.i("f7<1>").a(s.a).lf()
A.m1(s.e)},
fn(){var s=this.w,r=A.m(s)
r.i("fQ<1>").a(this)
if((s.b&8)!==0)r.i("f7<1>").a(s.a).kX()
A.m1(s.f)}}
A.eH.prototype={
jz(a){var s=this
A.m(s).i("bc<1>?").a(a)
if(a==null)return
s.r=a
if(a.c!=null){s.e|=128
a.cY(s)}},
fm(){},
fn(){},
fl(){return null},
eC(a){var s,r=this,q=r.r
if(q==null)q=r.r=new A.bc(A.m(r).i("bc<1>"))
q.k(0,a)
s=r.e
if((s&128)===0){s|=128
r.e=s
if(s<256)q.cY(r)}},
dw(a){var s,r=this,q=A.m(r).c
q.a(a)
s=r.e
r.e=s|64
r.d.kZ(r.a,a,q)
r.e&=4294967231
r.eH((s&4)!==0)},
dz(){var s,r=this,q=new A.iH(r),p=r.e|=8
if((p&128)!==0){s=r.r
if(s.a===1)s.a=3}if((p&64)===0)r.r=null
p=r.f=r.fl()
r.e|=16
if(p!=null&&p!==$.mg())p.hO(q)
else q.$0()},
eH(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=p&4294967167
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p&=4294967291
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=p^64
if(r)q.fm()
else q.fn()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.cY(q)},
$ifQ:1,
$icR:1}
A.iH.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.kY(s.c)
s.e&=4294967231},
$S:0}
A.f8.prototype={
hH(a,b,c,d){var s=this.$ti
s.i("~(1)?").a(a)
t.jE.a(c)
return this.a.jH(s.i("~(1)?").a(a),d,c,b===!0)},
kG(a){return this.hH(a,null,null,null)}}
A.ci.prototype={
sc4(a){this.a=t.lT.a(a)},
gc4(){return this.a}}
A.cO.prototype={
hK(a){this.$ti.i("cR<1>").a(a).dw(this.b)}}
A.h1.prototype={
hK(a){a.dz()},
gc4(){return null},
sc4(a){throw A.b(A.as("No events after a done."))},
$ici:1}
A.bc.prototype={
cY(a){var s,r=this
r.$ti.i("cR<1>").a(a)
s=r.a
if(s===1)return
if(s>=1){r.a=1
return}A.tj(new A.jK(r,a))
r.a=1},
k(a,b){var s=this,r=s.c
if(r==null)s.b=s.c=b
else{r.sc4(b)
s.c=b}}}
A.jK.prototype={
$0(){var s,r,q,p=this.a,o=p.a
p.a=0
if(o===3)return
s=p.$ti.i("cR<1>").a(this.b)
r=p.b
q=r.gc4()
p.b=q
if(q==null)p.c=null
r.hK(s)},
$S:0}
A.hf.prototype={}
A.iA.prototype={
kY(a){var s,r,q,p,o=this
t.O.a(a)
try{q=o.cs(o,a,t.H)
return q}catch(p){s=A.aB(p)
r=A.d4(p)
o.ck(o,s,r)}},
kZ(a,b,c){var s,r,q,p,o=this
c.i("~(0)").a(a)
c.a(b)
try{q=o.cr(o,a,b,t.H,c)
return q}catch(p){s=A.aB(p)
r=A.d4(p)
o.ck(o,s,r)}},
k5(a,b){return new A.iB(this,this.co(this,b.i("0()").a(a),b),b)},
h(a,b){var s
while(!1){s=null.gle(null).h(0,b)
return s}return null},
ck(a,b,c){var s=null
A.rx(b,t.l.a(c))
return},
cs(a,b,c){var s,r,q
c.i("0()").a(b)
r=$.a_
if(r===a)return b.$0()
s=r
$.a_=a
try{r=b.$0()
return r}finally{$.a_=s}q=null.ghR()
return null.lb(q,q.gfo(),a,b)},
cr(a,b,c,d,e){var s,r,q
d.i("@<0>").U(e).i("1(2)").a(b)
e.a(c)
r=$.a_
if(r===a)return b.$1(c)
s=r
$.a_=a
try{r=b.$1(c)
return r}finally{$.a_=s}q=null.ghR()
return null.lc(q,q.gfo(),a,b,c)},
jx(a,b,c,d,e,f,g){var s,r,q
e.i("@<0>").U(f).U(g).i("1(2,3)").a(b)
f.a(c)
g.a(d)
r=$.a_
if(r===a)return b.$2(c,d)
s=r
$.a_=a
try{r=b.$2(c,d)
return r}finally{$.a_=s}q=null.ghR()
return null.ld(q,q.gfo(),a,b,c,d)},
co(a,b,c){c.i("0()").a(b)
return b},
cp(a,b,c,d){c.i("@<0>").U(d).i("1(2)").a(b)
return b},
du(a,b,c,d,e){c.i("@<0>").U(d).U(e).i("1(2,3)").a(b)
return b},
iJ(a,b,c){return null},
bS(a,b){A.m0(a,t.O.a(b))
return}}
A.iB.prototype={
$0(){var s=this.a
return s.cs(s,this.b,this.c)},
$S(){return this.c.i("0()")}}
A.ko.prototype={
$0(){A.p9(this.a,this.b)},
$S:0}
A.bb.prototype={
gG(a){var s=this,r=new A.bW(s,s.r,A.m(s).i("bW<1>"))
r.c=s.e
return r},
gl(a){return this.a},
gT(a){return this.a===0},
gac(a){return this.a!==0},
ah(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return t.V.a(s[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
if(r==null)return!1
return t.V.a(r[b])!=null}else return this.iA(b)},
iA(a){var s=this.d
if(s==null)return!1
return this.cj(s[this.cb(a)],a)>=0},
gZ(a){var s=this.e
if(s==null)throw A.b(A.as("No elements"))
return A.m(this).c.a(s.a)},
ga3(a){var s=this.f
if(s==null)throw A.b(A.as("No elements"))
return A.m(this).c.a(s.a)},
k(a,b){var s,r,q=this
A.m(q).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.eL(s==null?q.b=A.lP():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.eL(r==null?q.c=A.lP():r,b)}else return q.ie(b)},
ie(a){var s,r,q,p=this
A.m(p).c.a(a)
s=p.d
if(s==null)s=p.d=A.lP()
r=p.cb(a)
q=s[r]
if(q==null)s[r]=[p.d6(a)]
else{if(p.cj(q,a)>=0)return!1
q.push(p.d6(a))}return!0},
H(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.eM(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.eM(s.c,b)
else return s.jp(b)},
jp(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.cb(a)
r=n[s]
q=o.cj(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.eN(p)
return!0},
n(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.dm()}},
eL(a,b){A.m(this).c.a(b)
if(t.V.a(a[b])!=null)return!1
a[b]=this.d6(b)
return!0},
eM(a,b){var s
if(a==null)return!1
s=t.V.a(a[b])
if(s==null)return!1
this.eN(s)
delete a[b]
return!0},
dm(){this.r=this.r+1&1073741823},
d6(a){var s,r=this,q=new A.ha(A.m(r).c.a(a))
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.dm()
return q},
eN(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.dm()},
cb(a){return J.a4(a)&1073741823},
cj(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.n(a[r].a,b))return r
return-1},
$ilv:1}
A.aU.prototype={
cb(a){return A.ct(a)&1073741823},
cj(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.ha.prototype={}
A.bW.prototype={
gB(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.b(A.aI(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.i("1?").a(r.a)
s.c=r.b
return!0}},
$iU:1}
A.D.prototype={
gG(a){return new A.bG(a,this.gl(a),A.aO(a).i("bG<D.E>"))},
aa(a,b){return this.h(a,b)},
gT(a){return this.gl(a)===0},
gac(a){return!this.gT(a)},
gZ(a){if(this.gl(a)===0)throw A.b(A.af())
return this.h(a,0)},
ga3(a){if(this.gl(a)===0)throw A.b(A.af())
return this.h(a,this.gl(a)-1)},
gak(a){if(this.gl(a)===0)throw A.b(A.af())
if(this.gl(a)>1)throw A.b(A.e2())
return this.h(a,0)},
ah(a,b){var s,r=this.gl(a)
for(s=0;s<r;++s){if(J.n(this.h(a,s),b))return!0
if(r!==this.gl(a))throw A.b(A.aI(a))}return!1},
b_(a,b){var s,r
A.aO(a).i("p(D.E)").a(b)
s=this.gl(a)
for(r=0;r<s;++r){if(b.$1(this.h(a,r)))return!0
if(s!==this.gl(a))throw A.b(A.aI(a))}return!1},
aQ(a,b){return A.iq(a,b,null,A.aO(a).i("D.E"))},
k(a,b){var s
A.aO(a).i("D.E").a(b)
s=this.gl(a)
this.sl(a,s+1)
this.j(a,s,b)},
ij(a,b,c){var s,r=this,q=r.gl(a),p=c-b
for(s=c;s<q;++s)r.j(a,s-p,r.h(a,s))
r.sl(a,q-p)},
cz(a,b){return new A.bB(a,A.aO(a).i("@<D.E>").U(b).i("bB<1,2>"))},
bk(a,b){var s,r=A.aO(a)
r.i("c(D.E,D.E)?").a(b)
s=b==null?A.rO():b
A.fO(a,0,this.gl(a)-1,s,r.i("D.E"))},
d_(a){return this.bk(a,null)},
aw(a,b,c,d){var s,r,q=A.aO(a)
q.i("D.E?").a(d)
s=d==null?q.i("D.E").a(d):d
A.b7(b,c,this.gl(a))
for(r=b;r<c;++r)this.j(a,r,s)},
R(a,b,c,d,e){var s,r,q,p,o
A.aO(a).i("l<D.E>").a(d)
A.b7(b,c,this.gl(a))
s=c-b
if(s===0)return
A.aJ(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.lh(d,e).ej(0,!1)
r=0}p=J.A(q)
if(r+s>p.gl(q))throw A.b(A.mI())
if(r<b)for(o=s-1;o>=0;--o)this.j(a,b+o,p.h(q,r+o))
else for(o=0;o<s;++o)this.j(a,b+o,p.h(q,r+o))},
v(a,b,c,d){return this.R(a,b,c,d,0)},
bG(a,b){var s=this.h(a,b)
this.ij(a,b,b+1)
return s},
hX(a,b,c){A.aO(a).i("l<D.E>").a(c)
this.v(a,b,b+c.length,c)},
C(a){return A.lo(a,"[","]")}}
A.H.prototype={
dT(a,b,c){var s=A.m(this)
return A.mR(this,s.i("H.K"),s.i("H.V"),b,c)},
aV(a,b){var s,r,q,p=A.m(this)
p.i("~(H.K,H.V)").a(b)
for(s=this.gap(),s=s.gG(s),p=p.i("H.V");s.u();){r=s.gB()
q=this.h(0,r)
b.$2(r,q==null?p.a(q):q)}},
av(a,b){A.m(this).i("X<H.K,H.V>").a(b).aV(0,new A.hR(this))},
gb8(){return this.gap().ed(0,new A.hS(this),A.m(this).i("ai<H.K,H.V>"))},
aO(a,b){var s,r,q,p,o,n=this,m=A.m(n)
m.i("p(H.K,H.V)").a(b)
s=A.i([],m.i("t<H.K>"))
for(r=n.gap(),r=r.gG(r),m=m.i("H.V");r.u();){q=r.gB()
p=n.h(0,q)
if(b.$2(q,p==null?m.a(p):p))B.a.k(s,q)}for(m=s.length,o=0;o<s.length;s.length===m||(0,A.a9)(s),++o)n.H(0,s[o])},
a5(a){return this.gap().ah(0,a)},
gl(a){var s=this.gap()
return s.gl(s)},
gT(a){var s=this.gap()
return s.gT(s)},
gac(a){var s=this.gap()
return s.gac(s)},
C(a){return A.lw(this)},
$iX:1}
A.hR.prototype={
$2(a,b){var s=this.a,r=A.m(s)
s.j(0,r.i("H.K").a(a),r.i("H.V").a(b))},
$S(){return A.m(this.a).i("~(H.K,H.V)")}}
A.hS.prototype={
$1(a){var s=this.a,r=A.m(s)
r.i("H.K").a(a)
s=s.h(0,a)
if(s==null)s=r.i("H.V").a(s)
return new A.ai(a,s,r.i("ai<H.K,H.V>"))},
$S(){return A.m(this.a).i("ai<H.K,H.V>(H.K)")}}
A.hT.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.K(a)
r.a=(r.a+=s)+": "
s=A.K(b)
r.a+=s},
$S:35}
A.bM.prototype={
gT(a){return this.gl(this)===0},
gac(a){return this.gl(this)!==0},
av(a,b){var s
A.m(this).i("l<1>").a(b)
for(s=b.gG(b);s.u();)this.k(0,s.gB())},
gak(a){var s,r=this
if(r.gl(r)>1)throw A.b(A.e2())
s=r.gG(r)
if(!s.u())throw A.b(A.af())
return s.gB()},
C(a){return A.lo(this,"{","}")},
aQ(a,b){return A.n2(this,b,A.m(this).c)},
gZ(a){var s=this.gG(this)
if(!s.u())throw A.b(A.af())
return s.gB()},
ga3(a){var s,r=this.gG(this)
if(!r.u())throw A.b(A.af())
do s=r.gB()
while(r.u())
return s},
aa(a,b){var s,r
A.aJ(b,"index")
s=this.gG(this)
for(r=b;s.u();){if(r===0)return s.gB();--r}throw A.b(A.hJ(b,b-r,this,"index"))},
$iy:1,
$il:1,
$ibL:1}
A.f3.prototype={}
A.h8.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.jf(b):s}},
gl(a){return this.b==null?this.c.a:this.bq().length},
gT(a){return this.gl(0)===0},
gac(a){return this.gl(0)>0},
gap(){if(this.b==null){var s=this.c
return new A.ag(s,A.m(s).i("ag<1>"))}return new A.h9(this)},
j(a,b,c){var s,r,q=this
A.E(b)
if(q.b==null)q.c.j(0,b,c)
else if(q.a5(b)){s=q.b
s[b]=c
r=q.a
if(r==null?s!=null:r!==s)r[b]=null}else q.h3().j(0,b,c)},
av(a,b){t.P.a(b).aV(0,new A.jB(this))},
a5(a){if(this.b==null)return this.c.a5(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
H(a,b){if(this.b!=null&&!this.a5(b))return null
return this.h3().H(0,b)},
n(a){var s,r=this
if(r.b==null)r.c.n(0)
else{if(r.c!=null)B.a.n(r.bq())
r.a=r.b=null
s=t.z
r.c=A.B(s,s)}},
aV(a,b){var s,r,q,p,o=this
t.lc.a(b)
if(o.b==null)return o.c.aV(0,b)
s=o.bq()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.kb(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.b(A.aI(o))}},
bq(){var s=t.mi.a(this.c)
if(s==null)s=this.c=A.i(Object.keys(this.a),t.s)
return s},
h3(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.B(t.N,t.z)
r=n.bq()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.j(0,o,n.h(0,o))}if(p===0)B.a.k(r,"")
else B.a.n(r)
n.a=n.b=null
return n.c=s},
jf(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.kb(this.a[a])
return this.b[a]=s}}
A.jB.prototype={
$2(a,b){this.a.j(0,A.E(a),b)},
$S:25}
A.h9.prototype={
gl(a){return this.a.gl(0)},
aa(a,b){var s=this.a
if(s.b==null)s=s.gap().aa(0,b)
else{s=s.bq()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=s[b]}return s},
gG(a){var s=this.a
if(s.b==null){s=s.gap()
s=s.gG(s)}else{s=s.bq()
s=new J.cz(s,s.length,A.a7(s).i("cz<1>"))}return s},
ah(a,b){return this.a.a5(b)}}
A.k3.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:13}
A.k2.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:13}
A.fo.prototype={}
A.fr.prototype={}
A.fA.prototype={
bY(a,b){var s=A.rr(a,this.gkg().a)
return s},
gkg(){return B.ax}}
A.hM.prototype={}
A.iz.prototype={
ka(a){var s,r,q,p,o=a.length,n=A.b7(0,null,o)
if(n===0)return new Uint8Array(0)
s=n*3
r=new Uint8Array(s)
q=new A.k4(r)
if(q.iP(a,0,n)!==n){p=n-1
if(!(p>=0&&p<o))return A.a(a,p)
q.dP()}return new Uint8Array(r.subarray(0,A.hn(0,q.b,s)))}}
A.k4.prototype={
dP(){var s,r=this,q=r.c,p=r.b,o=r.b=p+1
q.$flags&2&&A.d(q)
s=q.length
if(!(p<s))return A.a(q,p)
q[p]=239
p=r.b=o+1
if(!(o<s))return A.a(q,o)
q[o]=191
r.b=p+1
if(!(p<s))return A.a(q,p)
q[p]=189},
jY(a,b){var s,r,q,p,o,n=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=n.c
q=n.b
p=n.b=q+1
r.$flags&2&&A.d(r)
o=r.length
if(!(q<o))return A.a(r,q)
r[q]=s>>>18|240
q=n.b=p+1
if(!(p<o))return A.a(r,p)
r[p]=s>>>12&63|128
p=n.b=q+1
if(!(q<o))return A.a(r,q)
r[q]=s>>>6&63|128
n.b=p+1
if(!(p<o))return A.a(r,p)
r[p]=s&63|128
return!0}else{n.dP()
return!1}},
iP(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c){s=c-1
if(!(s>=0&&s<a.length))return A.a(a,s)
s=(a.charCodeAt(s)&64512)===55296}else s=!1
if(s)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=a.length,o=b;o<c;++o){if(!(o<p))return A.a(a,o)
n=a.charCodeAt(o)
if(n<=127){m=k.b
if(m>=q)break
k.b=m+1
r&2&&A.d(s)
s[m]=n}else{m=n&64512
if(m===55296){if(k.b+4>q)break
m=o+1
if(!(m<p))return A.a(a,m)
if(k.jY(n,a.charCodeAt(m)))o=m}else if(m===56320){if(k.b+3>q)break
k.dP()}else if(n<=2047){m=k.b
l=m+1
if(l>=q)break
k.b=l
r&2&&A.d(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>6|192
k.b=l+1
s[l]=n&63|128}else{m=k.b
if(m+2>=q)break
l=k.b=m+1
r&2&&A.d(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>12|224
m=k.b=l+1
if(!(l<q))return A.a(s,l)
s[l]=n>>>6&63|128
k.b=m+1
if(!(m<q))return A.a(s,m)
s[m]=n&63|128}}}return o}}
A.hl.prototype={
eT(a,b,c,d){var s,r,q,p,o,n,m,l=this
t.L.a(a)
s=A.b7(b,c,a.length)
if(b===s)return""
if(a instanceof Uint8Array){r=a
q=r
p=0}else{q=A.qF(a,b,s)
s-=b
p=b
b=0}if(s-b>=15){o=l.a
n=A.qE(o,q,b,s)
if(n!=null){if(!o)return n
if(n.indexOf("\ufffd")<0)return n}}n=l.d9(q,b,s,!0)
o=l.b
if((o&1)!==0){m=A.qG(o)
l.b=0
throw A.b(A.r(m,a,p+l.c))}return n},
d9(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.b.P(b+c,2)
r=q.d9(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.d9(a,s,c,d)}return q.kd(a,b,c,d)},
kd(a,b,a0,a1){var s,r,q,p,o,n,m,l,k=this,j="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE",i=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA",h=65533,g=k.b,f=k.c,e=new A.bP(""),d=b+1,c=a.length
if(!(b>=0&&b<c))return A.a(a,b)
s=a[b]
A:for(r=k.a;;){for(;;d=o){if(!(s>=0&&s<256))return A.a(j,s)
q=j.charCodeAt(s)&31
f=g<=32?s&61694>>>q:(s&63|f<<6)>>>0
p=g+q
if(!(p>=0&&p<144))return A.a(i,p)
g=i.charCodeAt(p)
if(g===0){p=A.eo(f)
e.a+=p
if(d===a0)break A
break}else if((g&1)!==0){if(r)switch(g){case 69:case 67:p=A.eo(h)
e.a+=p
break
case 65:p=A.eo(h)
e.a+=p;--d
break
default:p=A.eo(h)
e.a=(e.a+=p)+p
break}else{k.b=g
k.c=d-1
return""}g=0}if(d===a0)break A
o=d+1
if(!(d>=0&&d<c))return A.a(a,d)
s=a[d]}o=d+1
if(!(d>=0&&d<c))return A.a(a,d)
s=a[d]
if(s<128){for(;;){if(!(o<a0)){n=a0
break}m=o+1
if(!(o>=0&&o<c))return A.a(a,o)
s=a[o]
if(s>=128){n=m-1
o=m
break}o=m}if(n-d<20)for(l=d;l<n;++l){if(!(l<c))return A.a(a,l)
p=A.eo(a[l])
e.a+=p}else{p=A.cL(a,d,n)
e.a+=p}if(n===a0)break A
d=o}else d=o}if(a1&&g>32)if(r){c=A.eo(h)
e.a+=c}else{k.b=77
k.c=a0
return""}k.b=g
k.c=f
c=e.a
return c.charCodeAt(0)==0?c:c}}
A.h3.prototype={
C(a){return this.br()},
$ida:1}
A.W.prototype={
gc7(){return A.pz(this)}}
A.dP.prototype={
C(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.hF(s)
return"Assertion failed"}}
A.bQ.prototype={}
A.b2.prototype={
gde(){return"Invalid argument"+(!this.a?"(s)":"")},
gdd(){return""},
C(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.K(p),n=s.gde()+q+o
if(!s.a)return n
return n+s.gdd()+": "+A.hF(s.geb())},
geb(){return this.b}}
A.eq.prototype={
geb(){return A.nI(this.b)},
gde(){return"RangeError"},
gdd(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.K(q):""
else if(q==null)s=": Not greater than or equal to "+A.K(r)
else if(q>r)s=": Not in inclusive range "+A.K(r)+".."+A.K(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.K(r)
return s}}
A.fu.prototype={
geb(){return A.j(this.b)},
gde(){return"RangeError"},
gdd(){if(A.j(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gl(a){return this.f}}
A.eA.prototype={
C(a){return"Unsupported operation: "+this.a}}
A.fT.prototype={
C(a){return"UnimplementedError: "+this.a}}
A.bO.prototype={
C(a){return"Bad state: "+this.a}}
A.fp.prototype={
C(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.hF(s)+"."}}
A.fG.prototype={
C(a){return"Out of Memory"},
gc7(){return null},
$iW:1}
A.ev.prototype={
C(a){return"Stack Overflow"},
gc7(){return null},
$iW:1}
A.j4.prototype={
C(a){return"Exception: "+this.a}}
A.bo.prototype={
C(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.v.d1(e,0,75)+"..."
return g+"\n"+e}for(r=e.length,q=1,p=0,o=!1,n=0;n<f;++n){if(!(n<r))return A.a(e,n)
m=e.charCodeAt(n)
if(m===10){if(p!==n||!o)++q
p=n+1
o=!1}else if(m===13){++q
p=n+1
o=!0}}g=q>1?g+(" (at line "+q+", character "+(f-p+1)+")\n"):g+(" (at character "+(f+1)+")\n")
for(n=f;n<r;++n){if(!(n>=0))return A.a(e,n)
m=e.charCodeAt(n)
if(m===10||m===13){r=n
break}}l=""
if(r-p>78){k="..."
if(f-p<75){j=p+75
i=p}else{if(r-f<75){i=r-75
j=r
k=""}else{i=f-36
j=f+36}l="..."}}else{j=r
i=p
k=""}return g+l+B.v.d1(e,i,j)+k+"\n"+B.v.aX(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.K(f)+")"):g}}
A.l.prototype={
cz(a,b){return A.fl(this,A.m(this).i("l.E"),b)},
ed(a,b,c){var s=A.m(this)
return A.pr(this,s.U(c).i("1(l.E)").a(b),s.i("l.E"),c)},
ah(a,b){var s
for(s=this.gG(this);s.u();)if(J.n(s.gB(),b))return!0
return!1},
b_(a,b){var s
A.m(this).i("p(l.E)").a(b)
for(s=this.gG(this);s.u();)if(b.$1(s.gB()))return!0
return!1},
ej(a,b){var s=A.m(this).i("l.E")
if(b)s=A.ah(this,s)
else{s=A.ah(this,s)
s.$flags=1
s=s}return s},
gl(a){var s,r=this.gG(this)
for(s=0;r.u();)++s
return s},
gT(a){return!this.gG(this).u()},
gac(a){return!this.gT(this)},
aQ(a,b){return A.n2(this,b,A.m(this).i("l.E"))},
gZ(a){var s=this.gG(this)
if(!s.u())throw A.b(A.af())
return s.gB()},
ga3(a){var s,r=this.gG(this)
if(!r.u())throw A.b(A.af())
do s=r.gB()
while(r.u())
return s},
gak(a){var s,r=this.gG(this)
if(!r.u())throw A.b(A.af())
s=r.gB()
if(r.u())throw A.b(A.e2())
return s},
aa(a,b){var s,r
A.aJ(b,"index")
s=this.gG(this)
for(r=b;s.u();){if(r===0)return s.gB();--r}throw A.b(A.hJ(b,b-r,this,"index"))},
C(a){return A.pd(this,"(",")")}}
A.ai.prototype={
C(a){return"MapEntry("+A.K(this.a)+": "+A.K(this.b)+")"}}
A.aw.prototype={
ga1(a){return A.f.prototype.ga1.call(this,0)},
C(a){return"null"}}
A.f.prototype={$if:1,
M(a,b){return this===b},
ga1(a){return A.en(this)},
C(a){return"Instance of '"+A.fI(this)+"'"},
gad(a){return A.kF(this)},
toString(){return this.C(this)}}
A.hi.prototype={
C(a){return""},
$ib9:1}
A.il.prototype={
gbZ(){var s,r=this.b
if(r==null)r=$.lC.$0()
s=r-this.a
if($.mk()===1e6)return s
return s*1000}}
A.bP.prototype={
gl(a){return this.a.length},
C(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.ft.prototype={
h(a,b){var s=!0
if(typeof b!="number")s=typeof b=="string"
if(s)A.mE(b)
return this.a.get(b)},
C(a){return"Expando:"+this.b}}
A.i0.prototype={
C(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.kQ.prototype={
$1(a){var s=this.a,r=s.$ti
a=r.i("1/?").a(this.b.i("0/?").a(a))
s=s.a
if((s.a&30)!==0)A.k(A.as("Future already completed"))
s.d3(r.i("1/").a(a))
return null},
$S:6}
A.kR.prototype={
$1(a){if(a==null)return this.a.hr(new A.i0(a===undefined))
return this.a.hr(a)},
$S:6}
A.fs.prototype={}
A.cW.prototype={
br(){return"_RamCodec."+this.b}}
A.jM.prototype={
gaJ(){return this.a===B.m?0:this.f-this.d+1},
gaI(){return this.a===B.m?0:this.r-this.e+1},
ghl(a){return this.a===B.D?0:this.b.length<<2>>>0}}
A.ep.prototype={
kM(a){var s,r,q,p=this.a.c,o=a.a.c
if(p===o)return!0
s=p.a
if(s!==o.a||p.d!==o.d||p.e!==o.e||p.f!==o.f||p.r!==o.r)return!1
if(s===B.m)return!0
s=p.b
r=s.length
q=o.b
if(r!==q.length)return!1
return A.oi(s,0,q,0,r)}}
A.cX.prototype={}
A.hd.prototype={
gbA(){var s=this,r=s.b,q=r>0&&s.e>0,p=s.f
return q?B.b.a4(p*r,s.e):p},
bi(a){var s,r=this.c
if(r!=null){if(a>=0&&a<r.length){if(!(a>=0&&a<r.length))return A.a(r,a)
s=r[a]}else s=null
return s}return this.d.h(0,a)},
es(a,b){var s,r,q,p,o=this,n=o.c
if(n!=null){if(a>=0&&a<n.length){B.a.j(n,a,b)
if(a<o.z)o.z=a
return}s=A.B(t.S,t.nS)
for(r=n.length,q=0;q<r;++q){p=n[q]
if(p!=null)s.j(0,q,p)}s.j(0,a,b)
o.c=null
o.d=s
return}o.d.j(0,a,b)},
c5(){var s,r,q,p,o=this,n=o.c
if(n!=null){for(s=o.z,r=n.length;s<r;++s){if(!(s>=0))return A.a(n,s)
q=n[s]
if(q!=null){o.z=s
return q}}o.z=r
return null}p=o.d
return p.a===0?null:new A.cF(p,A.m(p).i("cF<2>")).gZ(0)}}
A.hA.prototype={
kl(){var s=this,r=s.ay
if(r<=0)return;--r
s.ay=r
if(r>0)return
for(r=s.fx,r=new A.ab(r,r.r,r.e,A.m(r).i("ab<2>"));r.u();)s.f4(r.d)},
hC(a,b){var s,r,q
if(b<=0)return!1
s=this.y.h(0,a)
if(s!=null&&s.e>=b)return!0
r=this.fx.h(0,a)
if(r!=null)if(!(r.w&&b===1&&r.y>=1))q=r.x&&r.f===b&&r.y>=b
else q=!0
else q=!1
return q},
hY(a){var s=a==null||a.length===0?null:a
if(s==this.a)return
this.dX()
this.a=s},
iH(a){var s=this.id,r=s.length
if(r>=a)return s
while(r<a)r*=2
this.ok=0
return this.id=new Uint8Array(r)},
jn(a){var s=this,r=s.id
if(r.length<=524288){s.ok=0
return}if(a<=65536){if(++s.ok>=16){s.id=new Uint8Array(65536)
s.ok=0}}else s.ok=0},
iI(a){var s,r=this.k1,q=r.length
if(q>=a)return r
s=Math.max(16384,q)
while(s<a)s*=2
return this.k1=new Uint32Array(s)},
da(a){var s,r=this.k3,q=r.length
if(q>=a)return r
s=Math.max(16384,q)
while(s<a)s*=2
return this.k3=new Uint32Array(s)},
ev(){var s=this
s.ok=0
if(s.id.length>65536)s.id=new Uint8Array(65536)
if(s.k1.length>16384)s.k1=new Uint32Array(0)
if(s.k3.length>16384)s.k3=new Uint32Array(0)},
kN(a,b){var s=this.y.h(0,a),r=s==null?null:s.bi(b)
if(r==null)return null
if(this.w&&r.d===0&&r.e===0)return null
return new A.ep(r)},
ke(a,b,c,d,e,f,g){var s,r,q=this,p=a.a
q.bP(p)
s=p.c
if(q.d8(s,b,c,d,e,f,g)){r=q.w
q.ch=r?p.d:0
q.CW=r?p.e:0
q.cy=s.a===B.m
q.db=s.d
q.dx=s.e
q.dy=s.f
q.fr=s.r
return!0}q.aH(p)
return!1},
d8(a,b,c,d,e,f,g){var s,r,q,p,o=a.a
if(o===B.m)return!0
s=a.gaJ()
r=a.gaI()
if(o===B.V){o=e===0&&d===s
q=a.b
p=c+f*d
if(o)B.k.v(b,p,p+q.length,q)
else A.m9(q,0,s,b,p+e,d,0,0,s,r)
return!0}o=a.b
return A.pI(o,o.length,b,c,d,e,f,s,r,g)},
iE(a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a1.a
if(a0[0]){s=a.w?A.cK(null,0,0,a5,a2,0,0,0,0):B.a8
a0=$.me()
return new A.cp([$.hu(),B.m,s.a,s.b,0,0,0,0,a0])}r=a0[3]
q=a0[4]
p=a0[1]-r+1
o=a0[2]-q+1
n=p*o
if(a.b<=0){if(a.w){m=A.cK(a4,a3,a5,a5,a2,r,q,p,o)
l=m.a
k=m.b}else{l=0
k=0}j=$.me()
i=$.hu()
h=a0[3]
g=a0[4]
return new A.cp([i,B.m,l,k,a0[1],a0[2],h,g,j])}f=a.iI(n)
e=A.pK(a4,a3,a5,a5,a2,r,q,p,o,f,n,a.w)
d=e.c
l=e.a
k=e.b
if(d>0&&d<n){c=new Uint32Array(d)
B.k.v(c,0,d,f)
j=$.hu()
i=a0[3]
h=a0[4]
return new A.cp([j,B.c_,l,k,a0[1],a0[2],i,h,c])}b=new Uint32Array(n)
A.m9(a4,a3,a5,b,0,p,r,q,p,o)
j=$.hu()
i=a0[3]
h=a0[4]
return new A.cp([j,B.V,l,k,a0[1],a0[2],i,h,b])},
eo(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m,l,k,j,i=this
i.CW=i.ch=0
i.cy=!1
i.fr=i.dy=i.dx=i.db=0
s=h*e
if(d<0||d>=g||a<0||a+s>b.length)return!1
r=i.y.h(0,c)
q=r==null?null:r.bi(d)
if(q!=null){i.bP(q)
p=q.c
o=p.a===B.m
n=o||p.gaJ()<h||p.gaI()<e
if(n)A.fM(b,a,s)
m=p.d
l=p.e
if(i.d8(p,b,a,h,m,l,n)){if(i.w){k=q.d
if(k===0&&q.e===0){if(o)j=A.cK(null,0,0,h,e,0,0,0,0)
else{p.gaJ()
p.gaI()
j=A.cK(b,a,h,h,e,m,l,p.gaJ(),p.gaI())}k=q.d=j.a
q.e=j.b}i.ch=k
i.CW=q.e}i.cy=o
i.db=m
i.dx=l
i.dy=p.f
i.fr=p.r
return!0}i.aH(q)}return!1},
en(a,b,c,d,e,f,g){return this.eo(0,a,b,c,d,e,f,g)},
hN(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j=this,i=g*d,h=i<<2>>>0
if(c<0||c>=f||a.length<h){j.CW=j.ch=0
return!1}s=a.byteOffset
if((s&3)===0)return j.en(J.mu(B.o.gb6(a),a.byteOffset,i),b,c,d,e,f,g)
r=j.y.h(0,b)
q=r==null?null:r.bi(c)
if(q!=null&&q.c.a!==B.D){j.bP(q)
p=q.c
s=p.a
o=s===B.m
n=o||p.gaJ()<g||p.gaI()<d
m=!0
if(o)A.fL(a,0,h)
else if(s===B.V)A.pL(p.b,a,0,g,p.d,p.e,p.gaJ(),p.gaI(),n,h)
else{s=p.b
m=A.pJ(s,s.length,a,0,g,p.d,p.e,p.gaJ(),p.gaI(),n,n,h)}if(m){if(j.w){s=q.d
if(s===0&&q.e===0){l=j.da(i)
A.oY(a,i,l)
k=o?A.cK(null,0,0,g,d,0,0,0,0):A.cK(l,0,g,g,d,p.d,p.e,p.gaJ(),p.gaI())
s=q.d=k.a
q.e=k.b}j.ch=s
j.CW=q.e}j.cy=o
j.db=p.d
j.dx=p.e
j.dy=p.f
j.fr=p.r
return!0}j.aH(q)}l=j.da(i)
m=j.en(l,b,c,d,e,f,g)
if(m)A.oZ(l,i,a)
return m},
d0(a,b,c,d,e,f,g,h,i,a0){var s,r,q,p,o,n,m,l,k,j=this
if(c<0||c>=i||g<0||g+a0*d>h.length)return new A.dA([0,0,0,0,0])
s=a==null?A.oc(h,a0,d,g):a
r=j.iE(s,d,g,h,a0).a
q=r[2]
j.ch=q
p=r[3]
j.CW=p
o=s.a
j.cy=o[0]
j.db=o[3]
j.dx=o[4]
j.dy=o[1]
j.fr=o[2]
if(j.b>0){o=r[1]
n=r[8]
m=r[0]
l=r[6]
k=r[7]
j.ji(m,o,b,q,p,c,r[4],r[5],l,k,i,n)}q=r[1]===B.D?0:r[8].length<<2>>>0
return new A.dA([q,0,0,r[2],r[3]])},
i2(a,b,c,d,e,f,g,h){return this.d0(null,a,b,c,d,e,0,f,g,h)},
kh(a){var s,r=this.fx.H(0,a)
if(r!=null)try{r.c.dW()}catch(s){}return!1},
cv(a,b,c,d,e,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=a1*c
if(b<0||e<0||b>=a0||e>=a0)return new A.dx([!1,0,0,0])
s=g.y.h(0,a)
r=s==null?null:s.bi(b)
q=r!=null
p=0
o=0
if(q){g.bP(r)
if(g.w){if(r.d===0&&r.e===0){n=r.c
if(n.a===B.m){m=A.cK(null,0,0,a1,c,0,0,0,0)
r.d=m.a
r.e=m.b}else{l=g.da(f)
k=n.gaJ()<a1||n.gaI()<c
if(k)A.fM(l,0,f)
j=n.d
i=n.e
if(g.d8(n,l,0,a1,j,i,k)){n.gaJ()
n.gaI()
h=A.cK(l,0,a1,a1,c,j,i,n.gaJ(),n.gaI())
r.d=h.a
r.e=h.b}}}p=r.d
o=r.e}g.jg(a,e,r,a0)
j=r.c
g.cy=j.a===B.m
g.db=j.d
g.dx=j.e
g.dy=j.f
g.fr=j.r}if(q){g.ch=p
g.CW=o}return new A.dx([q,0,p,o])},
ko(a){var s,r,q,p,o=this
o.z.H(0,a)
s=o.y.H(0,a)
if(s==null)return
r=s.c
if(r!=null)r=new A.eD(r,t.o_)
else{r=s.d
r.toString
r=new A.cF(r,A.m(r).i("cF<2>"))}r=r.gG(r)
while(r.u()){q=r.gB()
o.dl(q)
q=q.c
if(--q.w===0){p=o.at
o.at=p-(q.a===B.D?0:q.b.length<<2>>>0)}}},
dX(){var s,r,q,p
for(r=this.fx,q=new A.ab(r,r.r,r.e,A.m(r).i("ab<2>"));q.u();){s=q.d
this.f4(s)
try{s.c.dW()}catch(p){}}r.n(0)},
ho(){var s=this
s.y.n(0)
s.z.n(0)
s.as=s.Q=null
s.at=0
s.ev()},
dk(a){var s=a.r=this.as
a.w=null
if(s!=null)s.w=a
else this.Q=a
this.as=a},
dl(a){var s=a.r,r=a.w
if(s!=null)s.w=r
else this.Q=r
if(r!=null)r.r=s
else this.as=s
a.w=a.r=null},
bP(a){var s,r=this,q=++r.ax
a.f=q
s=r.y.h(0,a.a)
if(s!=null){s.x=q;++s.y}if(r.as===a)return
r.dl(a)
r.dk(a)},
jg(a,b,c,d){var s,r,q,p=this,o=c.c,n=p.b
if(n<=0||o.ghl(0)>n)return
n=p.y
s=n.h(0,a)
if(s==null){s=A.lQ(a,d)
n.j(0,a,s)}else if(d>0)s.b=d
r=s.bi(b)
if(r!=null){if(r.c===o){p.bP(r)
return}p.aH(r)
s=n.h(0,a)
if(s==null){s=A.lQ(a,d)
n.j(0,a,s)}}++o.w
q=new A.cX(a,b,o,c.d,c.e,++p.ax)
s.es(b,q);++s.e
s.x=q.f
p.dk(q)
p.dL(s)},
ji(a,b,c,d,e,a0,a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=b===B.D?0:a6.length<<2>>>0,f=h.b
if(f<=0||g>f)return
f=h.y
s=f.h(0,c)
if(s!=null){if(a5>0)s.b=a5
r=s.bi(a0)
if(r!=null){h.aH(r)
s=f.h(0,c)}}q=s==null
p=q?null:s.e
if(p==null)p=0
o=q?null:s.f
if(o==null)o=0
n=q?null:s.b
if(n==null)n=a5
q=p+1
m=o+g
l=h.h7(n,q,m)
k=++h.ax
if(n>0)m=B.b.a4(m*n,q)
q=h.z
if(l){q.k(0,c)
h.iL(g)
if(h.at+g>h.b)return}else{q.H(0,c)
if(!h.fi(g,m,c))return}s=f.h(0,c)
if(s==null){s=A.lQ(c,a5)
f.j(0,c,s)}if(a5>0)s.b=a5
j=new A.jM(b,a6,a,a3,a4,a1,a2)
j.w=1
i=new A.cX(c,a0,j,d,e,k)
s.x=k
s.es(a0,i);++s.e
s.f+=g
h.at+=g
h.dk(i)
h.dL(s)},
h7(a,b,c){var s,r
if(a>0&&b>=1&&b<a){s=B.b.a4(c*a,b)
r=this.b
return s>(b===1?B.b.P(r*5,4):r)}return!1},
dL(a){var s=this.z,r=a.a
if(this.h7(a.b,a.e,a.f))s.k(0,r)
else s.H(0,r)},
iL(a){var s,r,q,p,o,n=this,m=n.z,l=A.m(m),k=l.i("bW<1>"),j=n.y
l=l.c
for(;;){if(!(n.at+a>n.b&&m.a!==0))break
A:{r=new A.bW(m,m.r,k)
r.c=m.e
for(;;){if(!r.u()){s=null
break}q=r.d
p=j.h(0,q==null?l.a(q):q)
if(p!=null&&p.e>0){s=p
break}}if(s==null){m.n(0)
break}o=s.c5()
if(o==null){m.H(0,s.a)
break A}n.aH(o)}}},
fi(a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=null
for(s=a6.y,r=A.m(s).i("ab<2>"),q=a6.z,p=A.m(q),o=p.i("bW<1>"),p=p.c,n=a9>0,m=a9*10;a6.at+a8>a6.b;){l=!1
if(q.a!==0){for(k=new A.bW(q,q.r,o),k.c=q.e,j=a7;k.u();){i=k.d
if(i==null)i=p.a(i)
h=s.h(0,i)
if(h==null||h.e===0)continue
if(i!==b0){j=h
break}if(j==null)j=h}if(j!=null){g=j.c5()
l=g!=null
if(l)a6.aH(g)
else q.H(0,j.a)}}if(l)continue
f=Math.max(16,s.a*12)
for(k=new A.ab(s,s.r,s.e,r),e=a7,d=e;k.u();){c=k.d
i=c.e
if(i<=0||c.a===b0)continue
b=a6.ax
a=c.x
if(b-a>f){if(d==null||a<d.x)d=c
continue}b=c.b
if(!(b>0&&i>=b)){i=!0
if(e!=null)if(c.gbA()<=e.gbA())if(c.gbA()===e.gbA()){i=c.a
b=e.a
if(i===b)i=0
else i=i<b?-1:1
i=i>0}else i=!1
if(i)e=c}}if(d!=null){g=d.c5()
if(g!=null){a6.aH(g)
continue}}if(e!=null){a0=!1
if(b0!=null)if(n){if(a9<=e.gbA())if(a9===e.gbA()){k=e.a
if(b0===k)k=0
else k=b0<k?-1:1
k=k>0}else k=a0
else k=!0
a0=k}if(a0)return!1
g=e.c5()
if(g!=null){a6.aH(g)
continue}}for(k=new A.ab(s,s.r,s.e,r),a1=a7,a2=!1,a3=!0;k.u();){a4=k.d
i=a4.e
if(i<=0||a4.a===b0)continue
b=a4.b
if(b>0&&i>=b&&a6.ax-a4.x<=f){if(a1==null||a4.f>a1.f)a1=a4}else a3=!1
a2=!0}if(b0!=null&&a2&&a3&&a1!=null){if(n&&m<a1.f*9){g=a1.c5()
if(g!=null){a6.aH(g)
continue}}return!1}a5=a6.Q
if(a5==null)break
a6.aH(a5)}return a6.at+a8<=a6.b},
j5(a){return this.fi(a,0,null)},
aH(a){var s,r,q,p,o,n,m,l=this
l.dl(a)
s=l.y
r=a.a
q=s.h(0,r)
p=q!=null
if(p){o=a.b
n=q.c
if(n!=null){if(o>=0&&o<n.length)B.a.j(n,o,null)}else q.d.H(0,o);--q.e}o=a.c
if(--o.w===0){m=o.ghl(0)
l.at-=m
if(p){o=q.f
q.f=o>m?o-m:0}}if(p)if(q.e<=0){s.H(0,r)
l.z.H(0,r)}else l.dL(q)},
f4(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=a.ax
if(c<0&&!a.ch){a.CW=!1
return}try{if(c>=0){s=c
r=a.ay
q=r-s+1
if(q===1){p=A.lj(d.go,0,null)
c=a.Q
g=s
if(!(g>=0&&g<c.length))return A.a(c,g)
B.a6.eu(p,0,c[g],B.W)}else{o=q*16
n=d.iH(o)
m=A.lj(n,0,o)
for(l=0,c=a.Q,g=c.length;l<q;++l){k=s+l
j=l*16
f=k
if(!(f>=0&&f<g))return A.a(c,f)
B.a6.eu(m,j,c[f],B.W)}a.c.l6(36+s*16,n,0,o)
d.jn(o)}}if(a.ch){c=a.w?2:0
i=c|(a.x?1:0)
c=d.fy
h=A.lj(c,0,null)
g=h
g.$flags&2&&A.d(g,11)
g.setUint32(0,i,!0)
g=h
f=a.y
g.$flags&2&&A.d(g,11)
g.setUint32(4,f,!0)
a.c.l6(20,c,0,8)}}catch(e){++d.p1}finally{a.ay=a.ax=-1
a.CW=a.ch=!1}},
skL(a){this.d=A.j(a)},
sk9(a){this.w=A.az(a)}}
A.hQ.prototype={}
A.ig.prototype={
$0(){var s,r=this.a.a+1,q=this.b,p=this.c,o=p.length
for(;;){if(r<q){if(!(r>=0&&r<o))return A.a(p,r)
s=p[r]===0}else s=!1
if(!s)break;++r}return r},
$S:1}
A.ih.prototype={
$0(){var s,r=this,q=r.a.a+3,p=r.b,o=r.c,n=o.length,m=r.d
for(;;){if(q<p){if(!(q>=0&&q<n))return A.a(o,q)
s=o[q]===m}else s=!1
if(!s)break;++q}return q},
$S:1}
A.kf.prototype={
$2(a,b){return this.a.A(a,b)},
$S:14}
A.ke.prototype={
$8(a,b,c,d,e,f,g,h){this.a.a6(g,h,a,b,c,d,e,f,this.b)},
$S:15}
A.dg.prototype={
jv(a,b){var s,r=this,q=a.b
if(q.gbh()||r.x.b.gbh()){s=r.c
if(!(s instanceof A.hc))throw A.b(A.as("Compile with FastLottieOptions(indexProperties: true) before binding properties"))
return A.fE(s.hf(a,b),r.w,r.a,b,s,r.d)}q=A.nK(b,q)
return A.fE(new A.cS(a,q,null,new A.Z(t.g)).bK(r.e),r.w,r.a,b,r.c,r.d)},
gbN(){return this.e}}
A.i7.prototype={
iz(a){return},
eU(a){if(this.k1!=null)B.a.k(this.go,a)
else a.a.a2()},
eV(){var s,r=this.go
if(r.length===0)return
for(s=0;s<r.length;++s)r[s].a.a2()
B.a.n(r)},
bu(){var s=this
s.ay=0/0
s.ax=s.at=null
s.cy=s.cx=s.CW=0},
aR(){if(!this.r)return
return},
iQ(){if(!this.r)return
this.r=!1
this.y=null
return},
h_(a,b,c,d,e,f,g,h,i,j,k,l,m){return!1},
jJ(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){return!1},
jK(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){return!1},
jM(a,b,c,d,e,f,g){return!1},
jN(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){return!1},
jL(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0){return!1},
fO(a,b,c,d,e,f,g,h,i,j,k){var s=this,r=s.db,q=r.H(0,a)
if(q==null)return null
if(q.b===b&&q.c===c&&q.d===d&&q.e===e&&q.f===f&&q.r===g&&q.w===h&&q.x===i&&q.y===j&&q.z===k){r.j(0,a,q)
return q.Q}s.id=s.id-q.as
s.eU(q.Q)
return null},
dv(a,b,c,d,e,f,g,h,i,j,k,a0){var s,r,q,p,o,n,m=this,l=96+a0.b*8
if(l>131072)return
s=m.db
r=s.$ti.i("ag<1>")
q=m.go
for(;;){if(!(m.id+l>1048576||s.a>=256))break
p=new A.ag(s,r).gG(0)
if(!p.u())A.k(A.af())
o=s.H(0,p.gB())
m.id=m.id-o.as
n=o.Q
if(m.k1!=null)B.a.k(q,n)
else n.a.a2()}r=m.k1
r.toString
s.j(0,a,new A.cN(r,b,c,d,e,f,g,h,i,j,k,a0.kb(),l))
m.id+=l},
jG(a,b){var s,r=this,q=r.k2,p=q.h(0,a)
if(p!=null){if(p.b===b)return p.e?null:p
if(p.c==null){p.b=b
p.e=!1}}else if(q.a<256&&r.k3+256<=524288){s=r.k1
s.toString
q.j(0,a,new A.cY(s,b))
r.k3+=256}return null},
iN(a,b,c,d){var s,r,q,p=this,o=a.e=!0,n=p.gct()
n.n(0)
s=p.gdF()
r=b.f
if(s.hw(c,d,r>>>2&3,r>>>4&3,b.r,a.b,n)?n.f<2:o)return null
q=n.f*8+n.r*9
o=p.k3+q
if(o>524288)return null
p.k3=o
a.e=!1
a.d+=q
return a.c=n.dV()},
dE(a,b){var s,r,q,p=this.cJ,o=p.h(0,a)
if(o!=null)return o.b
s=this.gf3()
s.n(0)
A.hp(a,b,0.01,s)
if(p.a>=512)return s
r=s.dV()
q=this.k1
q.toString
p.j(0,a,new A.at(q,r,t.lP))
return r},
jF(a,b,c,d){var s,r,q,p=this,o=p.cJ,n=o.h(0,a)
if(n!=null)return n.b
s=A.dk(p.x1,d)
A.nF(a,b,0.01,s,p,c,d)
if(o.a>=512)return s
r=s.dV()
q=p.k1
q.toString
o.j(0,a,new A.at(q,r,t.lP))
return r},
iU(a){var s=this.cK,r=s.H(0,a)
if(r==null)return null
s.j(0,a,r)
return r.b},
gbw(){var s=this.k4
if(s==null){s=new A.cI(2048)
s.bM(2048)
s=this.k4=new A.aT(s)}return s},
gd5(){var s=this.ok
if(s==null){s=new A.cI(2048)
s.bM(2048)
s=this.ok=new A.aT(s)}return s},
gcm(){var s=this.p1
if(s==null){s=new A.cI(2048)
s.bM(2048)
s=this.p1=new A.aT(s)}return s},
gcn(){var s=this.p2
return s==null?this.p2=A.cd(32,512):s},
gh6(){var s=this.p3
return s==null?this.p3=A.cd(32,512):s},
gaU(){var s=this.p4
return s==null?this.p4=A.cd(32,512):s},
gct(){var s=this.R8
return s==null?this.R8=A.cd(32,512):s},
gf3(){var s=this.RG
return s==null?this.RG=A.cd(32,512):s},
gcd(){var s=this.cE
if(s==null)s=this.cE=new A.bE(new Float64Array(256))
return s},
gdF(){var s,r,q=this.cF
if(q==null){q=new Float64Array(256)
s=new Float64Array(256)
r=new Float64Array(256)
q=this.cF=new A.ip(this.a.d,new A.bE(q),new A.bE(s),new A.bE(r),new A.bE(new Float64Array(256)))}return q},
iS(a,b,c,d){var s=this,r=s.bB,q=!1
if(a<r.length)if(r[a]===b){r=s.e_
if(!(a<r.length))return A.a(r,a)
if(r[a]===c){r=s.e0
if(!(a<r.length))return A.a(r,a)
r=r[a]===d}else r=q}else r=q
else r=q
if(r){r=s.cD
if(!(a<r.length))return A.a(r,a)
return r[a]}return null},
jh(a,b,c,d){var s,r,q
for(s=this.bB,r=this.e_,q=this.e0;s.length<=a;){B.a.k(s,null)
B.a.k(r,0/0)
B.a.k(q,0/0)}B.a.j(s,a,b)
B.a.j(r,a,c)
B.a.j(q,a,d)},
ic(a,b){var s,r,q,p=this.cD
if(p.length<=a)B.a.sl(p,a+1)
if(!(a<p.length))return A.a(p,a)
s=p[a]
if(s==null){r=Math.max(16,b)
s=new Float64Array(r)
B.a.j(p,a,s)}q=s.length
if(q<b){while(q<b)q*=2
s=new Float64Array(q)
B.a.j(p,a,s)}return s},
f9(a){var s
for(s=this.y2;s.length<=a;)B.a.k(s,new Float64Array(6))
return s[a]},
iT(a,b){var s,r,q,p
if(this.c0===0)return null
s=this.cL.h(0,A.mX(a,b))
if(s==null)return null
for(r=J.A(s),q=0;q<r.gl(s);++q){p=r.h(s,q)
if(p.kJ(a,b))return p.d}return null},
fI(){var s,r,q,p,o
for(s=this.cL,r=new A.ab(s,s.r,s.e,A.m(s).i("ab<2>"));r.u();){q=r.d
for(p=J.A(q),o=0;o<p.gl(q);++o)p.h(q,o).d.a2()}s.n(0)
this.c0=0},
jo(){var s,r
for(s=this.e4,r=new A.ab(s,s.r,s.e,s.$ti.i("ab<2>"));r.u();)r.d.b.a2()
s.n(0)
this.fI()},
ds(a){var s,r,q,p,o=this.cQ++
for(s=this.hA;r=s.length,r<=o;){r=new Float64Array(0)
B.a.k(s,new A.hb(r,new Int32Array(0)))}if(!(o>=0))return A.a(s,o)
q=s[o]
if(++q.c>2147483647){o=q.b
B.f.aw(o,0,o.length,0)
q.c=1}if(q.b.length<a){p=Math.max(16,a)
q.a=new Float64Array(p*6)
q.b=new Int32Array(p)}return q},
eg(a){var s,r=this,q={},p=a.gbN()
if(r.at===p)r.bu()
s=r.bB
B.a.aw(s,0,s.length,null)
r.db.aO(0,new A.i8(r,p))
r.dx.aO(0,new A.i9(r,p))
if(r.dy<r.fx&&r.fr<4096)r.fy=!1
r.k2.aO(0,new A.ia(r,p))
r.cJ.aO(0,new A.ib(p))
r.cK.aO(0,new A.ic(p))
q.a=!1
r.e4.aO(0,new A.id(q,p))
if(q.a)r.bu()
r.cL.aO(0,new A.ie(r,p))},
hL(){var s,r,q,p,o,n=this
n.bu()
s=n.bB
B.a.aw(s,0,s.length,null)
n.eV()
for(s=n.db,r=new A.ab(s,s.r,s.e,s.$ti.i("ab<2>"));r.u();)r.d.Q.a.a2()
s.n(0)
n.id=0
for(s=n.dx,r=new A.ab(s,s.r,s.e,A.m(s).i("ab<2>"));r.u();){q=r.d
for(p=J.A(q),o=0;o<p.gl(q);++o)p.h(q,o).at.a.a2()}s.n(0)
n.fr=n.dy=0
n.fy=!1
n.k2.n(0)
n.k3=0
n.cJ.n(0)
n.cK.n(0)
n.jo()},
fJ(){var s=this,r=s.k4
if(r!=null)r.a.a2()
r=s.ok
if(r!=null)r.a.a2()
r=s.p1
if(r!=null)r.a.a2()
s.k4=s.ok=s.p1=null
A.lE(s.e1)
A.lE(s.e2)
A.lE(s.bC)
s.cE=s.R8=s.RG=s.p2=s.p3=s.p4=s.cG=s.cH=null
B.a.n(s.rx)
B.a.n(s.ry)
B.a.n(s.to)
B.a.n(s.x1)
B.a.n(s.x2)
s.xr=null
B.a.n(s.y1)
B.a.n(s.cD)
B.a.n(s.bB)
B.a.n(s.e_)
B.a.n(s.e0)
B.a.n(s.y2)
B.a.n(s.hx)
B.a.n(s.hz)
B.a.n(s.hA)
s.cF=null},
em(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=null
d.c_=0
if(a){d.bu()
d.cI=0
d.a.z=!1}s=d.a
r=s.at
if(r!=null)q=a||r.e>65536||r.c>8192||r.d>512
else q=!1
if(q){p=a?0:65536
if(a||r.e>p){$.q.fl_dense_trim(r.a,p)
r.e=0}o=a?0:8192
if(r.c>o){$.q.free(r.r)
$.q.free(r.w)
r.w=r.r=r.c=0}n=a?0:512
if(r.d>n){$.q.free(r.x)
$.q.free(r.y)
r.y=r.x=r.d=0}m=a?0:2048
if(r.Q>m){$.q.free(r.z)
r.Q=r.z=0}}if(a)s.ch=s.ay=null
else{q=s.ay
if(q!=null){q.r=0
q.p3=!1
q.k1=-1
q.id=0
l=q.a
k=Math.max(l,2048)
if(q.b.length>k){j=new Int32Array(l)
B.f.aw(j,0,l,-1)
q.b=j
q.at=!1
q.ax=0
q.ay=-1}else q.eI()
if(q.c.length>32768){q.c=new Int32Array(8192)
q.d=new Int32Array(8192)
q.e=new Int32Array(8192)
q.f=new Int32Array(8192)}if(q.w.length>131072){q.w=new Int32Array(0)
q.x=null
q.Q=0
q.as=!1}}s=s.ch
if(s!=null)s.a_()}if(a){d.hy=null
d.fK()
d.fJ()
return}for(s=d.e3,q=t.a,i=0;l=s.length,i<l;++i){h=s[i]
if(h!=null)if(i<4){if(h.e)l=$.hw()
else{l=h.c
if(l!=null){j=q.a(A.G($.q.memory).buffer)
g=h.b
l=new Uint32Array(j,l,g)}else{l=h.d
l.toString}}l=l.length>262144}else l=!0
else l=!1
if(l){h.a2()
B.a.j(s,i,c)}}if(l>4)B.a.sl(s,4)
A.er(d.rx)
A.er(d.ry)
A.er(d.to)
A.er(d.x1)
A.er(d.x2)
A.er(d.y1)
s=d.xr
if(s!=null)s.a_()
s=d.cD
if(s.length>2)B.a.sl(s,2)
q=d.bB
B.a.aw(q,0,q.length,c)
for(i=0;i<s.length;++i){q=s[i]
q=q==null?c:q.length
if((q==null?0:q)>4096)B.a.j(s,i,c)}s=d.cF
if(s!=null){s.b.a_()
s.c.a_()
s.d.a_()
s.e.a_()
s=s.f
if(s!=null)s.a_()}s=d.p2
if(s!=null)s.a_()
s=d.p3
if(s!=null)s.a_()
s=d.p4
if(s!=null)s.a_()
s=d.R8
if(s!=null)s.a_()
s=d.RG
if(s!=null)s.a_()
for(s=d.bC,q=s.length,f=0;f<s.length;s.length===q||(0,A.a9)(s),++f){e=s[f]
if(e!=null)e.a_()}s=d.k4
if(s!=null)s.a_()
s=d.ok
if(s!=null)s.a_()
s=d.p1
if(s!=null)s.a_()
s=d.cG
if(s!=null)s.a_()
s=d.cH
if(s!=null)s.a_()
for(s=d.e1,q=s.length,f=0;f<s.length;s.length===q||(0,A.a9)(s),++f){e=s[f]
if(e!=null)e.a_()}for(s=d.e2,q=s.length,f=0;f<s.length;s.length===q||(0,A.a9)(s),++f){e=s[f]
if(e!=null)e.a_()}s=d.cE
if(s!=null)s.a_()},
l4(){return this.em(!1)},
fK(){var s,r,q,p
for(s=this.e3,r=s.length,q=0;q<s.length;s.length===r||(0,A.a9)(s),++q){p=s[q]
if(p!=null)p.a2()}B.a.n(s)},
b3(a,b){var s,r,q
if(b>this.c_)this.c_=b
s=this.e3
if(s.length<=a)B.a.sl(s,a+1)
if(!(a<s.length))return A.a(s,a)
r=s[a]
if(r==null){q=A.hZ(b)
B.a.j(s,a,q)
return q}if(r.gt().length<b)r.aN(b,0)
return r},
fV(a){var s
for(s=this.hz;s.length<=a;)B.a.k(s,new Float64Array(6))
return s[a]}}
A.i8.prototype={
$2(a,b){var s
A.c1(a)
t.iQ.a(b)
if(b.a!==this.b)return!1
s=this.a
s.id=s.id-b.as
s.eU(b.Q)
return!0},
$S:61}
A.i9.prototype={
$2(a,b){var s,r,q,p,o,n,m
A.j(a)
t.fd.a(b)
for(s=J.A(b),r=s.gl(b)-1,q=this.b,p=this.a,o=p.go;r>=0;--r){n=s.h(b,r)
if(n.a===q){p.dy=p.dy-n.ax;--p.fr
m=n.at
if(p.k1!=null)B.a.k(o,m)
else m.a.a2()
s.bG(b,r)}}return s.gT(b)},
$S:65}
A.ia.prototype={
$2(a,b){var s
t.r.a(a)
t.be.a(b)
if(b.a!==this.b)return!1
s=this.a
s.k3=s.k3-b.d
return!0},
$S:69}
A.ib.prototype={
$2(a,b){A.c1(a)
return t.lP.a(b).a===this.a},
$S:76}
A.ic.prototype={
$2(a,b){A.c1(a)
return t.hN.a(b).a===this.a},
$S:81}
A.id.prototype={
$2(a,b){t.iB.a(a)
t.oU.a(b)
if(b.a!==this.b)return!1
this.a.a=!0
b.b.a2()
return!0},
$S:88}
A.ie.prototype={
$2(a,b){var s,r,q,p
A.j(a)
t.pi.a(b)
for(s=J.A(b),r=s.gl(b)-1,q=this.b,p=this.a;r>=0;--r)if(s.h(b,r).a===q){s.h(b,r).d.a2()
s.bG(b,r);--p.c0}return s.gT(b)},
$S:89}
A.hb.prototype={}
A.cY.prototype={}
A.at.prototype={}
A.cN.prototype={}
A.cQ.prototype={
kJ(a,b){var s,r,q,p,o
if(this.b!==a||this.c.length!==b.length)return!1
for(s=this.c,r=s.length,q=b.length,p=0;p<r;++p){o=s[p]
if(!(p<q))return A.a(b,p)
if(o!==b[p])return!1}return!0}}
A.kl.prototype={
$2(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a0.a
a1.n(0)
s=a0.b
s.n(0)
r=a0.c
A.hp(a2.a,r,a0.d,a1)
q=a0.e
p=a0.f
o=a0.r
n=a0.w
m=a0.x
l=a0.y
s.aF(a1,q,p,o,n,m,l)
k=a0.z
j=k.a
i=a0.Q
h=a0.as
g=a0.at
f=a0.ax
j.bF(s,!1,a3,i,h,g,f)
e=a2.e
if(e==null)d=null
else{r=e.q(r)
if(0>=r.length)return A.a(r,0)
r=r[0]
d=r}if(d==null)d=0
if(d!==0)r=a3.b===0&&d<0
else r=!0
if(r)return
c=k.gct()
c.n(0)
A.qW(a1,d,a0.ay,c,k.gdF())
s.n(0)
s.aF(c,q,p,o,n,m,l)
a1=k.bC
b=A.br(a1,3)
a=A.br(a1,4)
j.bF(s,!1,b,i,h,g,f)
a3.bm(a)
A.es(a,b,a3,d>0?2:3)},
$S:26}
A.kk.prototype={
$2(a,b){var s,r=this,q=r.Q,p=r.a,o=r.b,n=r.c,m=r.d,l=r.e,k=r.f,j=r.r,i=r.w,h=r.x,g=r.y,f=r.z
if(A.d_(a))A.dF(a,p,o,n,m,l,k,j,i,h,g,f,!1,b,q,r.as+1)
else{s=q.gaU()
s.n(0)
A.bv(a,p,o,n,m,l,k,j,0.0625,s,q,0,0)
q.a.bF(s,!1,b,i,h,g,f)}},
$S:27}
A.h_.prototype={
kW(a,b){var s
t.f9.a(a)
if(a==null)return b
s=a.h(0,this.a)
if(s==null)s=this.b
if(s==null){s=this.c
s.toString
s=A.k(s)}return s}}
A.iK.prototype={
i9(a,b){var s,r,q,p,o=A.eJ(b,B.u)
for(s=a.gb8(),s=s.gG(s),r=this.a;s.u();){q=s.gB()
p=q.a
r.j(0,p,o.bT(q.b,new A.e(new A.e(new A.e(B.l,"slots"),p),"p"),3,B.w,!0))}o.dg()}}
A.e.prototype={
bU(a){var s,r,q=this.a
if(q==null){a.a+="$"
return}q.bU(a)
s=this.b
if(A.o(s))a.a+="["+A.K(s)+"]"
else{r="."+A.K(s)
a.a+=r}},
C(a){var s,r=new A.bP("")
this.bU(r)
s=r.a
return s.charCodeAt(0)==0?s:s}}
A.ds.prototype={
br(){return"_LayerEffect."+this.b}}
A.h2.prototype={
cl(a){var s=this.c,r=a===0?0:a
s.$flags&2&&A.d(s,13)
s.setFloat64(0,r,!0)
return(s.getUint32(0,!0)*2654435761^s.getUint32(4,!0))>>>0},
eX(a){var s,r,q=this.a,p=q.a,o=p.length
if(a<=o)return
s=o<64?64:o*2
while(s<a)s*=2
r=new Float64Array(s)
B.h.v(r,0,this.d,p)
q.a=r},
hD(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=(((((l.cl(a)*16777619^l.cl(b))>>>0)*16777619^l.cl(c))>>>0)*16777619^l.cl(d))&1073741823,j=l.a,i=j.a,h=l.b,g=h.h(0,k),f=A.o(g)
if(f){s=i.length
if(g>>>0!==g||g>=s)return A.a(i,g)
r=!1
if(i[g]===a){q=g+1
if(!(q<s))return A.a(i,q)
if(i[q]===b){q=g+2
if(!(q<s))return A.a(i,q)
if(i[q]===c){r=g+3
if(!(r<s))return A.a(i,r)
r=i[r]===d
s=r}else s=r}else s=r}else s=r
if(s)return g}else if(t.L.b(g))for(s=g.length,r=i.length,p=0;p<s;++p){o=g[p]
if(!(o>=0&&o<r))return A.a(i,o)
q=!1
if(i[o]===a){n=o+1
if(!(n<r))return A.a(i,n)
if(i[n]===b){n=o+2
if(!(n<r))return A.a(i,n)
if(i[n]===c){q=o+3
if(!(q<r))return A.a(i,q)
q=i[q]===d}}}if(q)return o}o=l.d
s=o+4
l.eX(s)
m=j.a
m.$flags&2&&A.d(m)
j=m.length
if(!(o>=0&&o<j))return A.a(m,o)
m[o]=a
r=o+1
if(!(r<j))return A.a(m,r)
m[r]=b
r=o+2
if(!(r<j))return A.a(m,r)
m[r]=c
r=o+3
if(!(r<j))return A.a(m,r)
m[r]=d
l.d=s
if(g==null)h.j(0,k,o)
else if(f)h.j(0,k,A.i([g,o],t.X))
else B.a.k(t.L.a(g),o)
return o},
hb(a,b){var s=this,r=s.d,q=r+b
s.eX(q)
B.h.v(s.a.a,r,q,a)
s.d=q
return r}}
A.jC.prototype={
hI(a){var s=new A.cE($.mh(),a,$.mi(),$.lc(),this.a.e),r=this.b
B.a.k(r==null?this.b=A.i([],t.jc):r,s)
return s},
hd(a,b){var s,r,q,p,o,n,m,l=this.r
for(s=this.c,r=l,q=b,p=0;q>0;){o=B.b.P(r,256)
n=r-o*256
if(o===s.length)B.a.k(s,new Float64Array(256))
m=Math.min(q,256-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.h.R(s[o],n,n+m,a,p)
r=this.r+=m
p+=m
q-=m}return l},
he(a,b,c){var s,r,q,p,o,n,m,l,k,j=this
if(c){s=j.w
r=((s+3&4294967292)>>>0)-s
if(r>0){j.w=s+r
for(s=j.d;B.b.P(j.w+1024-1,1024)>s.length;)B.a.k(s,new Float32Array(1024))}}q=j.w
for(s=j.d,p=q,o=b,n=0;o>0;){m=B.b.P(p,1024)
l=p-m*1024
if(m===s.length)B.a.k(s,new Float32Array(1024))
k=Math.min(o,1024-l)
if(!(m>=0&&m<s.length))return A.a(s,m)
B.e.R(s[m],l,l+k,a,n)
p=j.w+=k
n+=k
o-=k}return q},
ha(a,b){var s,r,q,p,o,n,m,l=this.x
for(s=this.e,r=l,q=b,p=0;q>0;){o=B.b.P(r,512)
n=r-o*512
if(o===s.length)B.a.k(s,new Int32Array(512))
m=Math.min(q,512-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.f.R(s[o],n,n+m,a,p)
r=this.x+=m
p+=m
q-=m}return l},
hc(a,b){var s,r,q,p,o,n,m,l=this.y
for(s=this.f,r=l,q=b,p=0;q>0;){o=B.b.P(r,1024)
n=r-o*1024
if(o===s.length)B.a.k(s,new Float32Array(1024))
m=Math.min(q,1024-n)
if(!(o>=0&&o<s.length))return A.a(s,o)
B.e.R(s[o],n,n+m,a,p)
r=this.y+=m
p+=m
q-=m}return l},
kt(a){var s,r,q,p,o,n,m,l,k,j=this,i=j.a
i.e=a
s=j.r
if(s>0){r=new Float64Array(s)
s=j.c
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.r))break
n=q+Math.min(256,j.r-q)
if(!(p<o))return A.a(s,p)
B.h.v(r,q,n,s[p]);++p
q=n}i.a=r}B.a.n(j.c)
s=j.w
if(s>0){r=new Float32Array(s)
s=j.d
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.w))break
n=q+Math.min(1024,j.w-q)
if(!(p<o))return A.a(s,p)
B.e.v(r,q,n,s[p]);++p
q=n}i.b=r}B.a.n(j.d)
i.f=null
s=j.x
if(s>0){r=new Int32Array(s)
s=j.e
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.x))break
n=q+Math.min(512,j.x-q)
if(!(p<o))return A.a(s,p)
B.f.v(r,q,n,s[p]);++p
q=n}i.c=r}B.a.n(j.e)
s=j.y
if(s>0){r=new Float32Array(s)
s=j.f
q=0
p=0
for(;;){o=s.length
if(!(p<o&&q<j.y))break
n=q+Math.min(1024,j.y-q)
if(!(p<o))return A.a(s,p)
B.e.v(r,q,n,s[p]);++p
q=n}i.d=r}B.a.n(j.f)
m=j.b
if(m!=null)for(s=m.length,l=0;l<s;++l){k=m[l]
k.a=i.a
k.c=i.c
k.d=i.d
k.e=a}}}
A.he.prototype={
gdI(){var s,r=this,q=r.c
if(q===$){s=J.mt(B.e.gb6(r.b))
r.c!==$&&A.b0()
r.c=s
q=s}return q},
aD(a){var s,r,q=this,p=q.b
p.$flags&2&&A.d(p)
p[0]=a
s=q.c
if(s===$){r=J.mt(B.e.gb6(p))
q.c!==$&&A.b0()
q.c=r
s=r}if(0>=s.length)return A.a(s,0)
return s[0]},
bD(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(!b){if(a===0)return $.V()
if(a===1)return $.d6()
if(a===100)return $.aP()}s=h.aD(a)
r=((b?16:1)*16777619^s)&1073741823
q=h.a.h(0,r)
if(q instanceof A.F){p=q.a
p.toString
o=!1
if((q.c&2)!==0===b){n=p.length
if(n===1){if(0>=n)return A.a(p,0)
p=h.aD(p[0])===s}else p=o}else p=o
if(p)return q}else if(t.x.b(q))for(p=h.b,o=p.$flags|0,m=0;m<q.length;++m){l=q[m]
n=l.a
n.toString
k=!1
if((l.c&2)!==0===b){j=n.length
if(j===1){if(0>=j)return A.a(n,0)
n=n[0]
o&2&&A.d(p)
p[0]=n
n=h.gdI()
if(0>=n.length)return A.a(n,0)
n=n[0]===s}else n=k}else n=k
if(n)return l}p=new Float32Array(1)
p[0]=a
i=new A.F(p,null,b?2:0)
h.dt(r,q,i)
return i},
ea(a){return this.bD(a,!1)},
cS(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
if(!c){if(a===0&&b===0)return $.b1()
if(a===100&&b===100)return $.cw()}s=e.aD(a)
r=e.aD(b)
q=((((c?32:2)*16777619^s)>>>0)*16777619^r)&1073741823
p=e.a.h(0,q)
if(p instanceof A.F){o=p.a
o.toString
n=!1
if((p.c&2)!==0===c){m=o.length
if(m===2){if(0>=m)return A.a(o,0)
if(e.aD(o[0])===s){if(1>=m)return A.a(o,1)
o=e.aD(o[1])===r}else o=n}else o=n}else o=n
if(o)return p}else if(t.x.b(p))for(o=e.b,n=o.$flags|0,l=0;l<p.length;++l){k=p[l]
m=k.a
m.toString
j=!1
if((k.c&2)!==0===c){i=m.length
if(i===2){if(0>=i)return A.a(m,0)
h=m[0]
n&2&&A.d(o)
o[0]=h
h=e.gdI()
if(0>=h.length)return A.a(h,0)
if(h[0]===s){if(1>=i)return A.a(m,1)
o[0]=m[1]
m=h[0]===r}else m=j}else m=j}else m=j
if(m)return k}g=new Float32Array(2)
g[0]=a
g[1]=b
f=new A.F(g,null,c?2:0)
e.dt(q,p,f)
return f},
cR(a,b){return this.cS(a,b,!1)},
cT(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.aD(a),g=i.aD(b),f=i.aD(c),e=((((((a0?48:3)*16777619^h)>>>0)*16777619^g)>>>0)*16777619^f)&1073741823,d=i.a.h(0,e)
if(d instanceof A.F){s=d.a
s.toString
r=!1
if((d.c&2)!==0===a0){q=s.length
if(q===3){if(0>=q)return A.a(s,0)
if(i.aD(s[0])===h){if(1>=q)return A.a(s,1)
if(i.aD(s[1])===g){if(2>=q)return A.a(s,2)
s=i.aD(s[2])===f}else s=r}else s=r}else s=r}else s=r
if(s)return d}else if(t.x.b(d))for(s=i.b,r=s.$flags|0,p=0;p<d.length;++p){o=d[p]
q=o.a
q.toString
n=!1
if((o.c&2)!==0===a0){m=q.length
if(m===3){if(0>=m)return A.a(q,0)
l=q[0]
r&2&&A.d(s)
s[0]=l
l=i.gdI()
if(0>=l.length)return A.a(l,0)
if(l[0]===h){if(1>=m)return A.a(q,1)
s[0]=q[1]
if(l[0]===g){if(2>=m)return A.a(q,2)
s[0]=q[2]
q=l[0]===f}else q=n}else q=n}else q=n}else q=n
if(q)return o}k=new Float32Array(3)
k[0]=a
k[1]=b
k[2]=c
j=new A.F(k,null,a0?2:0)
i.dt(e,d,j)
return j},
dt(a,b,c){if(b==null)this.a.j(0,a,c)
else if(b instanceof A.F)this.a.j(0,a,A.i([b,c],t.d))
else B.a.k(t.x.a(b),c)}}
A.bU.prototype={
gN(){var s,r,q,p=this,o=p.ay
if(o===$){s=p.e
s===$&&A.J()
r=p.f
r===$&&A.J()
q=p.kF(s,r)
p.ay!==$&&A.b0()
p.ay=q
o=q}return o},
ge8(){var s,r=this,q=r.ch
if(q===$){s=B.a.b_(r.x,new A.j0())
r.ch!==$&&A.b0()
r.ch=s
q=s}return q},
fe(a){var s,r,q,p,o,n,m,l,k,j,i=a.y
if((i&40)===40)return $.bA()
if((i&16)!==0){i=this.b
i=i.c||i.b.gbh()||a.f!=null||a.r!=null||a.w!=null||a.x!=null}else i=!0
if(i)return a
s=a.a
r=a.b
q=a.c
p=a.d
o=a.e
n=(((((((A.ct(s)*16777619^A.ct(r))>>>0)*16777619^A.ct(q))>>>0)*16777619^A.ct(p))>>>0)*16777619^A.ct(o))&1073741823
m=this.k1
if(m==null)m=this.k1=A.B(t.S,t.K)
l=m.h(0,n)
if(l instanceof A.ay){if(l.a===s&&l.b===r&&l.c===q&&l.d===p&&l.e===o)return l
m.j(0,n,A.i([l,a],t.gt))
return a}if(t.fW.b(l)){for(i=l.length,k=0;k<i;++k){j=l[k]
if(j.a===s&&j.b===r&&j.c===q&&j.d===p&&j.e===o)return j}B.a.k(l,a)
return a}m.j(0,n,a)
return a},
fP(a){var s,r
if(a>=512)return new Float32Array(a)
s=this.fy
if(s!=null&&s.length>=a)return s
r=Math.max(256,a)
return this.fy=new Float32Array(r)},
dg(){var s,r,q,p,o,n=this,m=n.cy
if(m!=null){s=m.d
if(s===0)m.a.a=$.oo()
else{r=m.a
q=r.a
if(s<q.length){p=new Float64Array(s)
B.h.v(p,0,s,q)
r.a=p}}m.b.n(0)}m=n.cy
o=m==null?null:m.a
if(o==null)o=$.hv()
m=n.db
if(m!=null)m.kt(o)
n.at=n.dx=n.db=n.cy=null
n.a=B.u
n.k1=n.id=n.CW=n.go=n.fy=n.fx=n.fr=n.dy=null},
dS(a,b){var s,r,q,p=this,o=!0
if(a>0)if(a<b){o=p.e
o===$&&A.J()
s=p.f
s===$&&A.J()
s=o+a>=s
o=s}if(o)return a
if(p.gN())return 0
if(b>8192)return a
r=p.k2
if(r==null||r.length!==b){o=p.e
o===$&&A.J()
q=new A.jm(o,new Uint16Array(b))
q.hp(p,0,1,0,b)
r=p.k2=q.kv()}if(!(a>=0&&a<r.length))return A.a(r,a)
return r[a]},
c3(a,b,c,d){return B.a.b9(this.x,new A.j1(a,b,d,c))},
kF(a,b){return this.c3(a,b,!1,!0)},
ar(a,b){var s=this,r="Composition exceeds command budget (200000)",q=s.y+=a,p=s.CW
if(p!=null){B.a.j(p,0,p[0]+a)
if(p[0]>2e5)s.m(b,r)}else if(q>2e5)s.m(b,r)},
m(a,b){return A.k(new A.fV(b+" at "+a.C(0),null,null))},
aA(a,b,c){if(!t.P.b(b))this.m(c,"Expected object")
return b},
ef(a,b,c){var s
if(typeof a!="number"||!isFinite(a)){A:{if(A.o(c)){s=new A.e(b,c)
break A}if(typeof c=="string"){s=new A.e(b,c)
break A}s=b
break A}this.m(s,"Expected finite number")}return a},
a7(a,b){return this.ef(a,b,null)},
aM(a,b,c){var s,r=this.ef(a,b,c)
if(Math.abs(r)>34028234663852886e22){A:{if(A.o(c)){s=new A.e(b,c)
break A}s=b
break A}this.m(s,"Number exceeds float32 range")}return r},
c1(a,b){return this.aM(a,b,null)},
hm(a,b,c,d){var s,r,q,p,o,n
t.P.a(a)
s=t.gi
s.a(c)
s.a(d)
for(s=a.gap(),s=s.gG(s),r=this.b.e===B.q,q=b!==B.l;s.u();){p=s.gB()
if(c.ah(0,p))continue
if(r)o=!q||d.ah(0,p)
else o=!1
if(o){o=this.cx
if(o!=null){n=new A.bP("")
new A.e(b,p).bU(n)
p=n.a
o.j(0,p.charCodeAt(0)==0?p:p,"Ignored extra metadata")}}else this.m(new A.e(b,p),"Unsupported field")}},
Y(a,b,c){return this.hm(a,b,c,B.ac)},
hQ(a,b,c){t.P.a(a)
if(a.h(0,b)!=null&&!J.n(a.h(0,b),0)&&!J.n(a.h(0,b),!1))this.m(new A.e(c,b),"Unsupported nonzero "+b)},
hq(h8,h9,i0,i1,i2,i3,i4,i5,i6,i7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3=this,g4="layers",g5=null,g6="ip",g7="op",g8="fr",g9="Expected object",h0="hasMask",h1="tp",h2="td",h3="masksProperties",h4="shapes",h5="Invalid solid color",h6="refId",h7=t.P
h7.a(h8)
t.jg.a(h9)
t.h.a(i6)
t.gi.a(i4)
t.lx.a(i5)
t.kl.a(i0)
t.lG.a(i7)
g3.cx=i7
s=i1===B.l?B.bY:new A.e(i1,g4)
if(i3==null){r=$.mq()
A.pa(h8)
r=r.a.get(h8)}else r=i3
q=r!==!1
g3.CW=i0==null?A.i([1],t.X):i0
g3.Y(h8,B.l,B.bw)
g3.hQ(h8,"ddd",B.l)
p=h8.h(0,"slots")
if(p!=null)r=!(t.j.b(p)&&J.cy(p))
else r=!1
if(r){i6=g3.aA(0,p,new A.e(B.l,"slots"))
if(i6.gac(i6))g3.Q=!0}for(r=g3.b,o=r.e===B.q,n=t.f,m=t.j,l=0;l<3;++l){k=B.aG[l]
if(o&&k==="fonts"){j=h8.h(0,k)
if(n.b(j)&&j.gl(j)===1&&m.b(j.h(0,"list"))&&J.cy(m.a(j.h(0,"list")))){i=g3.cx
if(i!=null){h=new A.bP("")
new A.e(B.l,k).bU(h)
g=h.a
i.j(0,g.charCodeAt(0)==0?g:g,"Ignored empty font list")}continue}}f=h8.h(0,k)
i=!1
if(f!=null)if(!(m.b(f)&&J.cy(f)))i=!(n.b(f)&&f.gT(f))
if(i)g3.m(new A.e(B.l,k),"Unsupported "+k)}g3.c=g3.a7(h8.h(0,"w"),new A.e(B.l,"w"))
g3.d=g3.a7(h8.h(0,"h"),new A.e(B.l,"h"))
g3.e=g3.a7(h8.h(0,g6),new A.e(B.l,g6))
g3.f=g3.a7(h8.h(0,g7),new A.e(B.l,g7))
o=g3.r=g3.a7(h8.h(0,g8),new A.e(B.l,g8))
e=g3.f-g3.e
if(g3.c<=0||g3.d<=0||o<0.001||o>1e4||e<=0||e>36e3)g3.m(B.l,"Invalid bounds/timing")
o=h9==null
d=o?A.B(t.N,t.km):h9
if(o)for(l=0;l<2;++l){c=B.aD[l]
b=h8.h(0,c)
if(b==null)b=B.L
if(!m.b(b))g3.m(new A.e(B.l,c),"Expected asset definitions")
for(a=0;o=J.A(b),a<o.gl(b);++a){a0=new A.e(new A.e(B.l,c),a)
o=o.h(b,a)
if(!h7.b(o))g3.m(a0,g9)
a1=o.h(0,"id")
if(typeof a1!="string")g3.m(new A.e(B.l,c),"Expected asset id")
d.j(0,a1,new A.C(o,a0))}}a2=h8.h(0,g4)
if(!m.b(a2))g3.m(s,"Expected layers")
a3=i5==null?A.B(t.ai,t.c):i5
a4=new A.jS(g3,a2,s,new A.Z(t.eB),new A.aU(t.bY))
o=t.S
n=t.C
a5=A.B(o,n)
a6=A.B(n,o)
i=A.i([],t.G)
a7=new A.j5(g3,i)
a8=A.B(n,t.bj)
for(n=J.A(a2),g=g3.x,a9=i2==null,b0=t.K,b1=t.g,b2=!a9,b3=t.N,b4=t.z,a=0;a<n.gl(a2);++a){b5=new A.e(s,a)
g3.ar(1,b5)
b6=n.h(a2,a)
if(!h7.b(b6))g3.m(b5,g9)
g3.hm(b6,b5,B.bv,B.ab)
b7=b6.h(0,"bm")
if(b7==null)b8=0
else b8=A.o(b7)?b7:g5
if(b8==null||b8<0||b8>16)g3.m(new A.e(b5,"bm"),"Blend mode "+A.K(b6.h(0,"bm")))
for(b7=["ddd","ao"],b9=b7.length,l=0;l<b9;++l)g3.hQ(b6,b7[l],b5)
if(b6.h(0,h0)!=null&&!A.bg(b6.h(0,h0))&&!J.n(b6.h(0,h0),0)&&!J.n(b6.h(0,h0),1))g3.m(new A.e(b5,h0),"Expected boolean hasMask")
b7=b6.h(0,"tt")
if(b7==null)c0=0
else c0=A.o(b7)?b7:g5
if(c0==null||c0<0||c0>4)g3.m(new A.e(b5,"tt"),"Matte type")
if(b6.h(0,h1)!=null&&!J.n(b6.h(0,h1),0)){b7=!0
if(c0!==0)if(a!==0){b7=b6.h(0,h1)
b9=a-1
c1=J.O(n.h(a2,b9),"ind")
b7=!J.n(b7,c1==null?b9:c1)}if(b7)g3.m(new A.e(b5,h1),"Unsupported nonzero tp")}if(b6.h(0,h2)!=null&&!J.n(b6.h(0,h2),0)&&!J.n(b6.h(0,h2),1))g3.m(new A.e(b5,h2),"Matte source flag")
c2=g3.io(b6.h(0,h3),new A.e(b5,h3))
if(q){h7.a(b6)
a7.jX(b6,m.a(m.b(b6.h(0,h4))?b6.h(0,h4):B.L),b5,i)}b7=b6.h(0,"sr")
if(b7==null)b7=1
c3=g3.a7(b7,new A.e(b5,"sr"))
if(c3===0)g3.m(new A.e(b5,"sr"),"Invalid zero time stretch")
c4=b6.h(0,"ty")
b7=J.aN(c4)
if(!b7.M(c4,4)&&!b7.M(c4,3)&&!b7.M(c4,0)&&!b7.M(c4,1))g3.m(new A.e(b5,"ty"),"Layer type "+A.K(c4))
c5=g3.iD(b6.h(0,"ef"),new A.e(b5,"ef"),a2)
c6=c5.a
c7=c5.b
c8=g3.j0(b6.h(0,"sy"),new A.e(b5,"sy"))
if(c8!=null&&c6!=null)g3.m(new A.e(b5,"ef"),"Fill with Inner Shadow")
b9=c7==null
c1=!b9
if(c1)c9=!b7.M(c4,4)||c0!==0||b8!==0
else c9=!1
if(c9)g3.m(c7.b,"Set Matte requires a normal shape layer without a track matte")
if(!a9){c9=b6.h(0,"nm")
d0=i2.d
B.a.k(d0,typeof c9=="string"?c9:"")}d1=g3.dG(b6.h(0,"ks"),new A.e(b5,"ks"),i6)
if(b7.M(c4,4))d2=g3.iW(b6.h(0,h4),new A.e(b5,h4),a4,i6,i2)
else if(b7.M(c4,1)){c9=b6.h(0,"sw")
if(c9==null)c9=0
d3=g3.a7(c9,new A.e(b5,"sw"))
c9=b6.h(0,"sh")
if(c9==null)c9=0
d4=g3.a7(c9,new A.e(b5,"sh"))
d5=b6.h(0,"sc")
if(typeof d5!="string"||!B.v.i1(d5,"#"))g3.m(new A.e(b5,"sc"),h5)
d6=B.v.i4(d5,1)
c9=d6.length
if(c9===6&&A.ni(d6))d7=A.lB(d6,16)
else if(c9===3&&A.ni(d6)){d8=A.lB(d6,16)
d7=d8==null?g5:((B.b.K(d8,8)&15)*17<<16|(B.b.K(d8,4)&15)*17<<8|(d8&15)*17)>>>0}else d7=g5
if(d7==null)g3.m(new A.e(b5,"sc"),h5)
c9=B.b.K(d7,16)
d0=B.b.K(d7,8)
d9=g3.dx
if(d9==null)d9=g3.dx=new A.he(A.B(o,b0),new Float32Array(1))
e0=new A.aK(!1,!1,d9.cR(d3*0.5,d4*0.5),g3.dx.cR(d3,d4),$.V())
e1=g3.dx.cT((c9&255)/255,(d0&255)/255,(d7&255)/255,!0)
e2=$.aP()
e3=$.d6()
c9=[e0][0]
e4=new A.al(c9,e1,e2,e3,g5,20,4,g5,g5)
c9=$.bA()
d0=[e0][0]
d9=[e4][0]
d2=new A.M(d0,d9,c9)
if(!a9)i2.hJ(e4,b6)}else d2=g5
if(b7.M(c4,0)){a1=b6.h(0,h6)
e5=d.h(0,a1)
if(typeof a1!="string"||e5==null||!m.b(e5.a.h(0,g4)))g3.m(new A.e(b5,h6),"Missing precomposition")
e6=e5.a
e7=e5.b
if(i4.ah(0,a1))g3.m(new A.e(b5,h6),"Cyclic precomposition")
b7=b6.h(0,"w")
if(b7==null)b7=g3.c
e8=g3.a7(b7,new A.e(b5,"w"))
b7=b6.h(0,"h")
if(b7==null)b7=g3.d
e9=g3.a7(b7,new A.e(b5,"h"))
f0=e6.h(0,g6)!=null?g3.a7(e6.h(0,g6),new A.e(b5,h6)):0
f1=e6.h(0,g7)!=null?g3.a7(e6.h(0,g7),new A.e(b5,h6)):f0+(g3.f-g3.e)
f2=f1>f0?f1:f0+(g3.f-g3.e)
f3=e6.h(0,g8)!=null?g3.a7(e6.h(0,g8),new A.e(b5,h6)):g3.r
if(f3<0.001||f3>1e4)g3.m(new A.e(b5,h6),"Invalid precomp frame rate")
f4=new A.dz([a1,e8,e9,f0,f2])
f5=a3.h(0,f4)
if(f5==null){f6=a9?g5:i2.b.length
f5=A.eJ(r,g3.a)
b7=A.pm(["w",e8,"h",e9,"ip",f0,"op",f2,"fr",g3.r,"layers",e6.h(0,g4)],b3,b4)
c9=A.pn(b3)
c9.av(0,i4)
c9.k(0,a1)
f5.hq(b7,d,g3.CW,e7,i2,q,c9,a3,i6,i7)
a3.j(0,f4,f5)
if(b2){f6.toString
i2.e.j(0,f5,new A.aL(f6,i2.b.length,i2.d.length))}g3.y=g3.y+f5.y
f7=f5}else{g3.ar(f5.y,new A.e(b5,h6))
f8=new A.cS(g5,g5,g5,new A.Z(b1))
f7=f8.bK(f5)
if(!a9)i2.kc(f5,f8)}g3.z=B.I.cX(g3.z,f7.z)
g3.Q=B.I.cX(g3.Q,f7.Q)}else f7=g5
f9=b6.h(0,"tm")!=null?g3.S(b6.h(0,"tm"),new A.e(b5,"tm"),1,B.j):g5
b7=b6.h(0,g6)
if(b7==null)b7=g3.e
b7=g3.a7(b7,new A.e(b5,g6))
c9=b6.h(0,g7)
if(c9==null)c9=g3.f
c9=g3.a7(c9,new A.e(b5,g7))
d0=J.n(b6.h(0,"hd"),!0)
d9=b6.h(0,"st")
if(d9==null)d9=0
d9=g3.a7(d9,new A.e(b5,"st"))
g0=new A.ap(d1,d2,b7,c9,d0,f7,d9,c3,f9,b9?c0:1,c2,b8,c8,c6,c1)
if(!a9)i2.bI(g0,b6.h(0,"ks"))
if(!a9){b7=i2.d
if(0>=b7.length)return A.a(b7,-1)
b7.pop()}if(c1)a8.j(0,g0,c7)
B.a.k(g,g0)
b7=b6.h(0,"ind")
if(b7==null)a1=a
else a1=A.o(b7)?b7:g5
if(a1==null||a5.a5(a1))g3.m(new A.e(b5,"ind"),"Invalid/duplicate layer id")
a5.j(0,a1,g0)
g1=b6.h(0,"parent")
if(g1!=null){g2=A.o(g1)?g1:g5
if(g2==null)g3.m(new A.e(b5,"parent"),"Invalid parent id")
a6.j(0,g0,g2)}}g3.j3(a2,a5,a8,s)
g3.j4(a5,a6,s)
g3.fE()
g3.dg()
g3.cx=null},
k7(a,b,c){var s=null
return this.hq(a,s,s,B.l,b,s,B.ac,s,s,c)},
io(a,b){var s,r,q,p,o,n,m,l,k,j,i=this,h="pt"
if(a==null)return null
if(!t.j.b(a))i.m(b,"Expected list")
s=J.A(a)
if(s.gT(a))return null
r=A.i([],t.hi)
for(q=t.P,p=0;p<s.gl(a);++p){o=new A.e(b,p)
n=s.h(a,p)
if(!q.b(n))i.m(o,"Expected object")
i.Y(n,o,B.bu)
m=J.n(n.h(0,"inv"),!0)
l=A.hm(n.h(0,"mode"))
if(l==null)l="a"
if(!B.bD.ah(0,l))i.m(new A.e(o,"mode"),"Unsupported mask mode "+l)
if(n.h(0,h)==null)i.m(new A.e(o,h),"Missing mask path")
k=i.dr(n.h(0,h),new A.e(o,h))
j=n.h(0,"o")!=null?i.S(n.h(0,"o"),new A.e(o,"o"),1,B.x):$.aP()
B.a.k(r,new A.ax(k,l,j,m,n.h(0,"x")!=null?i.S(n.h(0,"x"),new A.e(o,"x"),1,B.j):null))}return r},
j3(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=this
t.j.a(a)
t.E.a(b)
t.ly.a(c)
for(s=i.x,r=0;r<s.length;++r){q=s[r]
if(q.y!==0&&!q.ax){if(r===0)i.m(new A.e(new A.e(d,r),"tt"),"Missing preceding matte source")
p=r-1
if(!(p>=0&&p<s.length))return A.a(s,p)
o=s[p]
if(o.y!==0)i.m(new A.e(new A.e(d,r),"tt"),"Chained matte")
q.ay=o
o.ch=!0
i.ar(4,new A.e(new A.e(d,r),"tt"))}}for(p=new A.aR(c,A.m(c).i("aR<1,2>")).gG(0);p.u();){n=p.d
m=n.a
l=n.b
k=l.b
o=b.h(0,l.a)
j=!0
if(o!=null)if(o.b!=null)if(!o.e)j=o!==m&&o.y!==0
if(j)i.m(k,"Set Matte requires a visible shape source without its own matte")
m.ay=o
i.ar(4,k)}for(p=J.A(a),r=0;r<s.length;++r){if(J.n(J.O(p.h(a,r),"td"),1)){if(!(r<s.length))return A.a(s,r)
j=!s[r].ch}else j=!1
if(j)i.m(new A.e(new A.e(d,r),"td"),"Unpaired matte source")}},
j4(a,b,c){var s,r,q,p,o=this
t.E.a(a)
t.ac.a(b)
if(b.a===0)return
for(s=new A.aR(b,A.m(b).i("aR<1,2>")).gG(0);s.u();){r=s.d
q=r.b
p=a.h(0,q)
if(p==null)o.m(c,"Missing parent "+q)
r.a.db=p
if(++p.CW===2)o.ax=!0}if(o.fc())o.m(c,"Cyclic parenting")},
fc(){var s,r,q,p,o
for(s=this.x,r=0;r<s.length;r=q){q=r+1
for(p=s[r];p!=null;p=p.db){o=p.cx
if(o===q)return!0
if(o!==0)break
p.cx=q}}return!1},
fE(){var s,r,q,p,o,n
for(s=this.x,r=0,q=0;p=s.length,q<p;++q){o=s[q]
if(o.e){o.ay=o.at=o.as=o.z=o.f=o.b=null
if(o.CW===0&&!o.ch)continue}if(r!==q){if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=o}n=r+1
o.cx=r
r=n}if(r!==p)B.a.sl(s,r)},
aP(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
for(s=this.x,r=s.length-1,q=!1,p=0,o=0,n=0,m=0;r>=0;--r){if(!(r<s.length))return A.a(s,r)
l=s[r]
if(!l.ch){if(!l.e)k=(l.b!=null||l.f!=null)&&a1>=l.c&&a1<l.d
else k=!1
k=!k}else k=!0
if(k)continue
k=l.a.e.q(a1)
if(0>=k.length)return A.a(k,0)
if(B.d.V(B.b.L(B.d.I(255*A.aV(k[0])/100),0,255)*l.c6(a1)/255)===0)continue
if(!l.aP(a1,a2,a3))continue
j=a2[0]
i=a2[1]
h=a2[2]
g=a2[3]
f=l.ay
if(f!=null){k=l.y
e=k===2||k===4
if(!f.e)k=(f.b!=null||f.f!=null)&&a1>=f.c&&a1<f.d
else k=!1
if(k){k=f.a.e.q(a1)
if(0>=k.length)return A.a(k,0)
d=B.d.V(B.b.L(B.d.I(255*A.aV(k[0])/100),0,255)*f.c6(a1)/255)>0}else d=!1
if(!d){if(!e)continue}else if(!e){if(!f.aP(a1,a2,a3))continue
c=a2[0]
if(c>j)j=c
b=a2[1]
if(b>i)i=b
a=a2[2]
if(a<h)h=a
a0=a2[3]
if(a0<g)g=a0
if(j>=h||i>=g)continue}}if(!q){m=g
n=h
o=i
p=j
q=!0}else{if(j<p)p=j
if(i<o)o=i
if(h>n)n=h
if(g>m)m=g}}if(!q)return!1
if(p<0)p=0
if(o<0)o=0
s=this.c
s===$&&A.J()
if(n>s)n=s
s=this.d
s===$&&A.J()
if(m>s)m=s
if(p>=n||o>=m)return!1
a2.$flags&2&&A.d(a2)
if(0>=4)return A.a(a2,0)
a2[0]=p
if(1>=4)return A.a(a2,1)
a2[1]=o
if(2>=4)return A.a(a2,2)
a2[2]=n
if(3>=4)return A.a(a2,3)
a2[3]=m
return!0},
bd(a,b,c){var s,r,q,p,o,n=this,m="sid"
t.h.a(b)
if(!t.P.b(a)||!a.a5(m))return a
s=a.h(0,m)
if(typeof s!="string"||s.length===0)n.m(new A.e(c,m),"Invalid property slot ID")
r=n.Q=!0
q=A.fC(a,t.N,t.z)
q.H(0,m)
if(b!=null?!b.a5(s):r)return q
p=new A.e(new A.e(B.l,"slots"),s)
o=n.aA(0,b.h(0,s),p).h(0,"p")
if(o instanceof A.cc){q.j(0,"k",o.b)
r=o.a
if(r!=null)q.j(0,"a",r)
r=o.c
if(r!=null)q.j(0,"x",r)}else q.av(0,n.aA(0,o,new A.e(p,"p")))
return q},
dG(a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=null,a6="3D transform"
t.h.a(a9)
if(a7==null)return $.bA()
s=a4.aA(0,a7,a8)
a4.Y(s,a8,B.bJ)
if(s.h(0,"rx")!=null)a4.m(new A.e(a8,"rx"),a6)
if(s.h(0,"ry")!=null)a4.m(new A.e(a8,"ry"),a6)
if(s.h(0,"rz")!=null)a4.m(new A.e(a8,"rz"),a6)
if(s.h(0,"or")!=null)a4.m(new A.e(a8,"or"),a6)
r=s.h(0,"sk")
q=r==null?$.V():a4.S(r,new A.e(a8,"sk"),1,B.j)
p=s.h(0,"sa")
o=p==null?$.V():a4.S(p,new A.e(a8,"sa"),1,B.j)
n=a4.bd(s.h(0,"p"),a9,a8)
if(t.f.b(n)&&J.n(n.h(0,"s"),!0)){m=new A.e(a8,"p")
l=a4.aA(0,n,m)
a4.Y(l,m,B.by)
k=l.h(0,"x")==null?$.V():a4.S(l.h(0,"x"),new A.e(m,"x"),1,B.j)
j=l.h(0,"y")==null?$.V():a4.S(l.h(0,"y"),new A.e(m,"y"),1,B.j)
n=a5}else{j=a5
k=j}i=s.h(0,"a")
h=i==null?$.b1():a4.bg(i,new A.e(a8,"a"),2,B.r,!0)
g=n==null?$.b1():a4.bg(n,new A.e(a8,"p"),2,B.r,!0)
f=a4.bd(s.h(0,"s"),a9,a8)
e=f==null?$.cw():a4.jP(f,new A.e(a8,"s"),2,B.az,100)
d=a4.bd(s.h(0,"r"),a9,a8)
c=d==null?$.V():a4.S(d,new A.e(a8,"r"),1,B.j)
b=a4.bd(s.h(0,"o"),a9,a8)
a=b==null?$.aP():a4.S(b,new A.e(a8,"o"),1,B.x)
a0=$.V()
a1=q===a0?a5:q
a2=o===a0?a5:o
a3=$.b1()
if(h===a3&&g===a3&&e===$.cw()&&c===a0&&a===$.aP()&&k==null&&j==null&&a1==null&&a2==null)return $.bA()
return a4.fe(A.hj(h,g,e,c,a,k,j,a1,a2))},
jR(a,b){return this.dG(a,b,null)},
iD(b8,b9,c0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=this,b3="Expected object",b4="en",b5="ef",b6="Missing layer control target",b7=t.j
b7.a(c0)
if(b8==null)return B.bl
if(!b7.b(b8))b2.m(b9,"Expected effects array")
for(s=J.aH(c0),r=t.t,q=t.P,p=b2.b.e===B.q,o=null,n=null,m=0;l=J.A(b8),m<l.gl(b8);++m){k=new A.e(b9,m)
l=l.h(b8,m)
if(!q.b(l))b2.m(new A.e(b9,m),b3)
j=A.nU(l)
i=j==null
if(i&&p&&A.o(l.h(0,"ty"))){l=b2.cx
if(l!=null){h=new A.bP("")
k.bU(h)
i=h.a
l.j(0,i.charCodeAt(0)==0?i:i,"Ignored unsupported visual effect")}continue}b2.Y(l,k,B.bF)
if(i)b2.m(k,"Unsupported visual effect")
if(J.n(l.h(0,b4),0)||J.n(l.h(0,b4),!1))continue
if(l.h(0,b4)!=null&&!J.n(l.h(0,b4),1)&&!J.n(l.h(0,b4),!0))b2.m(new A.e(k,b4),"Invalid effect enabled flag")
if(j!==B.ae){g=j===B.ad
if(o!=null||n!=null)b2.m(k,"Multiple visual effects")
f=g?B.aC:B.aJ
e=l.h(0,b5)
if(!b7.b(e)||J.aa(e)!==f.length)b2.m(new A.e(k,b5),"Invalid effect parameters")
d=new A.iN(b2,k,e,f)
c=new A.iO(b2,d,k)
if(g){for(l=[0,1,3,4,5],i=l.length,b=0;b<i;++b)c.$2(l[b],0)
o=new A.h5(d.$2$dimensions(2,3),d.$1(6))}else{for(l=[B.bf,B.bg,B.bh,B.bi,B.bj],i=l.length,b=0;b<i;++b){a=l[b]
c.$2(a.a,a.b)}a0=d.$1(0)
l=a0.q(0)
if(0>=l.length)return A.a(l,0)
a1=l[0]
a2=new A.e(new A.e(new A.e(k,b5),0),"v")
if(a0.a==null||a1<=0||a1!==B.d.eh(a1))b2.m(a2,"Expected a static layer index")
n=new A.C(B.d.I(a1),a2)}continue}a3=l.h(0,b5)
if(!b7.b(a3)||J.aa(a3)!==1)b2.m(k,"Invalid layer control")
l=J.hy(a3)
if(!q.b(l))b2.m(new A.e(new A.e(k,b5),0),b3)
b2.Y(l,new A.e(new A.e(k,b5),0),B.a9)
if(!J.n(l.h(0,"ty"),10)||!J.n(l.h(0,"mn"),"ADBE Layer Control-0001"))b2.m(k,"Unsupported effect control")
a0=b2.S(l.h(0,"v"),new A.e(new A.e(new A.e(k,b5),0),"v"),1,A.i([0],r))
a4=a0.a
if(a4!=null)for(l=a4.length,b=0;b<l;++b){a1=a4[b]
if(a1===B.d.eh(a1))i=a1!==0&&!s.b_(c0,new A.iL(a1))
else i=!0
if(i)b2.m(k,b6)}else{l=a0.b
l.toString
a5=b2.db
a6=l.f
a7=a6+l.r
for(l=l.a,i=l===a5.a,a=a5.d,a8=a6;a8<a7;++a8){if(i){a9=B.b.P(a8,1024)
if(!(a9>=0&&a9<a.length))return A.a(a,a9)
b0=a[a9]
b1=a8-a9*1024
if(!(b1>=0&&b1<1024))return A.a(b0,b1)
a1=b0[b1]}else{b0=l.b
if(!(a8>=0&&a8<b0.length))return A.a(b0,a8)
a1=b0[a8]}if(a1===B.d.eh(a1))b0=a1!==0&&!s.b_(c0,new A.iM(a1))
else b0=!0
if(b0)b2.m(k,b6)}}}return new A.C(o,n)},
j0(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
if(a!=null)s=t.j.b(a)&&J.cy(a)
else s=!0
if(s)return null
if(!t.j.b(a)||J.aa(a)!==1)d.m(b,"Expected one Inner Shadow style")
r=new A.e(b,0)
q=d.aA(0,J.hy(a),r)
if(!J.n(q.h(0,"ty"),2))d.m(new A.e(r,"ty"),"Unsupported layer style")
d.Y(q,r,B.bs)
p=new A.iS(d,q,r)
for(s=["s","ch","no"],o=s.length,n=0;n<o;++n){m=s[n]
if(!J.n(p.$2(m,0),0))d.m(new A.e(r,m),"Unsupported Inner Shadow parameter")}if(!J.n(p.$2("bm",1),1))d.m(new A.e(r,"bm"),"Inner Shadow requires Multiply")
l=d.S(q.h(0,"c"),new A.e(r,"c"),3,B.w)
if(l.a==null)d.m(new A.e(r,"c"),"Animated Inner Shadow")
k=l.q(0)
s=p.$2("o",100)
if(typeof s!=="number")return s.aX()
j=B.b.L(B.d.V(s*255/100),0,255)
s=p.$2("a",0)
if(typeof s!=="number")return s.aj()
i=B.d.aj(s,360)*3.141592653589793/180
h=p.$2("d",0)
if(h<0)d.m(new A.e(r,"d"),"Negative Inner Shadow distance")
if(h===0||j===0)return null
s=Math.cos(i)
o=Math.sin(i)
g=k.length
if(0>=g)return A.a(k,0)
f=B.b.L(B.d.V(k[0]*255),0,255)
if(1>=g)return A.a(k,1)
e=B.b.L(B.d.V(k[1]*255),0,255)
if(2>=g)return A.a(k,2)
return new A.h7(-s*h,o*h,(j<<24|f<<16|e<<8|B.b.L(B.d.V(k[2]*255),0,255))>>>0)},
dr(a,b){var s,r,q,p=this,o={}
o.a=o.b=null
o.c=!1
s=p.jQ(a,b,-1,A.i([],t.t),new A.iU(o),new A.iV(o,p,a))
p.ar(B.b.P(s.gbJ(),6),b)
r=o.b
q=r!==!1
return new A.ao(s,q,p.eJ(s,q,o.a),!1)},
dO(a,b,c,d){var s,r,q
if(!t.j.b(a)||J.aa(a)!==2)this.m(b,"Expected 2D path point")
s=J.A(a)
r=this.c1(s.h(a,0),b)
c.$flags&2&&A.d(c)
q=c.length
if(!(d>=0&&d<q))return A.a(c,d)
c[d]=r
r=d+1
s=this.c1(s.h(a,1),b)
if(!(r<q))return A.a(c,r)
c[r]=s},
eJ(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=a.b
if(c==null||d==null)return B.aF
s=d.b
r=b?1:2
for(q=c.length,p=c.$flags|0,o=0;o<s;++o){n=o*2
if(!(n<q))return A.a(c,n)
if(c[n]===0){p&2&&A.d(c)
c[n]=r}m=n+1
if(!(m<q))return A.a(c,m)
r=c[m]
if(r===0)r=c[n]}p=this.db
p.toString
l=A.aY(s,B.bk,!1,t.ni)
for(m=s-1,k=d.w,p=p.e,o=0;o<s;++o){j=o*2
if(!(j<q))return A.a(c,j)
i=c[j]===1;++j
if(!(j<q))return A.a(c,j)
h=c[j]
j=k+o
g=B.b.P(j,512)
if(!(g>=0&&g<p.length))return A.a(p,g)
f=p[g]
j-=g*512
if(!(j>=0&&j<512))return A.a(f,j)
j=f[j]
e=h!==0?h:B.o.h(c,Math.min(o+1,m)*2)
B.a.j(l,o,new A.C(i,(j&1)!==0?i:e===1))}return l},
jq(c2,c3,c4,c5,c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0=this,c1=null
t.P.a(c2)
t.u.a(c4)
t.R.a(c5)
s=new A.e(c3,"tr")
r=c0.aA(0,c2.h(0,"tr"),s)
c0.Y(r,s,B.bp)
q=c2.h(0,"m")
if(q==null)p=1
else p=A.o(q)?q:c1
q=p===1
if(!q&&p!==2)c0.m(new A.e(c3,"m"),"Repeater order")
if(c2.h(0,"c")==null)c0.m(new A.e(c3,"c"),"Missing repeater count")
o=c0.S(c2.h(0,"c"),new A.e(c3,"c"),1,B.j)
n=c0.S(c2.h(0,"o"),new A.e(c3,"o"),1,B.j)
m=c0.S(r.h(0,"so"),new A.e(s,"so"),1,B.x)
l=c0.S(r.h(0,"eo"),new A.e(s,"eo"),1,B.x)
k=A.fC(r,t.N,t.z)
k.H(0,"so")
k.H(0,"eo")
j=c0.jR(k,s)
if(o.a==null||n.a==null||(j.y&16)===0||m.a==null||l.a==null)c0.m(c3,"Animated repeater parameters")
k=o.q(0)
if(0>=k.length)return A.a(k,0)
i=k[0]
if(i<0||i>256)c0.m(new A.e(c3,"c"),"Repeater count outside 0..256")
h=B.d.bz(i)
k=n.q(0)
if(0>=k.length)return A.a(k,0)
g=k[0]
if(g!==(g<0?Math.ceil(g):Math.floor(g)))c0.m(new A.e(c3,"o"),"Fractional repeater offset")
c0.ar(h*(c6+2),c3)
k=$.bA()
f=new A.M(A.jz(c4),A.lO(c5),k)
B.a.n(c4)
B.a.n(c5)
k=j.a
e=k.a
e.toString
d=j.c.a
d.toString
c=j.b.a
c.toString
b=j.f
if(b==null)a=c1
else{b=b.q(0)
if(0>=b.length)return A.a(b,0)
b=b[0]
a=b}if(a==null){if(0>=c.length)return A.a(c,0)
a=c[0]}b=j.r
if(b==null)a0=c1
else{b=b.q(0)
if(0>=b.length)return A.a(b,0)
b=b[0]
a0=b}if(a0==null){if(1>=c.length)return A.a(c,1)
a0=c[1]}a1=c0.dx
if(a1==null)a1=c0.dx=A.jT()
a2=new A.iW(c0,s)
for(c=e.length,b=j.d,a3=d.length,a4=h-1,a5=h===1,a6=0;a6<h;++a6){a7=(q?a6:a4-a6)+g
if(a5){a8=m.q(0)
if(0>=a8.length)return A.a(a8,0)
a9=a8[0]}else{a8=m.q(0)
if(0>=a8.length)return A.a(a8,0)
a8=a8[0]
b0=l.q(0)
if(0>=b0.length)return A.a(b0,0)
b0=b0[0]
b1=m.q(0)
if(0>=b1.length)return A.a(b1,0)
a9=a8+(b0-b1[0])*a6/a4}a8=b.q(0)
if(0>=a8.length)return A.a(a8,0)
b2=a1.ea(a2.$1(a8[0]*a7))
if(0>=a3)return A.a(d,0)
a8=a2.$1(100*Math.pow(d[0]/100,a7))
if(1>=a3)return A.a(d,1)
b3=a1.cR(a8,a2.$1(100*Math.pow(d[1]/100,a7)))
a8=b2.q(0)
if(0>=a8.length)return A.a(a8,0)
if(a8[0]!==0){a8=b3.a
b0=a8.length
if(0>=b0)return A.a(a8,0)
b1=a8[0]
if(1>=b0)return A.a(a8,1)
b4=b1!==a8[1]}else b4=!1
if(b4){a8=$.cw()
b0=$.aP()
b1=A.nu(k,k,a8,b2,b0,c1,c1,c1,c1)
b5=[f][0]
b6=[f][0]
b7=new A.M(b5,b6,new A.ay(k,k,a8,b2,b0,c1,c1,c1,c1,b1))}else b7=f
if(0>=c)return A.a(e,0)
a8=a2.$1(e[0]+a*a7)
if(1>=c)return A.a(e,1)
a8=a1.cR(a8,a2.$1(e[1]+a0*a7))
b0=b4?$.V():b2
b1=a1.ea(a2.$1(a9))
b5=A.nu(k,a8,b3,b0,b1,c1,c1,c1,c1)
b6=[b7][0]
b8=[b7][0]
b9=new A.M(b6,b8,new A.ay(k,a8,b3,b0,b1,c1,c1,c1,c1,b5))
B.a.k(c4,b9)
B.a.k(c5,b9)}},
fj(a,b){var s
t.u.a(a)
s=A.i([],t.lQ)
new A.iT(this,new A.aU(t.eP),b,s).$1(a)
return s},
j8(a,b,c){var s,r,q,p,o,n,m=this,l=null
t.h.a(c)
if(a==null)return new A.C($.le(),l)
if(!t.P.b(a)||!a.a5("sid"))return new A.C(m.bT(a,b,3,B.w,!0),l)
o=m.Q=!0
s=a.h(0,"sid")
if(typeof s=="string"?s.length===0:o)m.m(new A.e(b,"sid"),"Invalid color slot ID")
m.Y(a,b,B.bz)
r=m.a.h(0,s)
try{q=m.jA(s,a,b,c)
o=r
if(o==null)o=q
return new A.C(o,new A.h_(s,q,l))}catch(n){o=A.aB(n)
if(o instanceof A.fV){p=o
if(r==null)throw n
return new A.C(r,new A.h_(s,l,p))}else throw n}},
jA(a,b,c,d){var s,r,q,p,o,n,m,l=this
A.E(a)
s=t.P
s.a(b)
t.h.a(d)
if(d==null||!d.a5(a)){s=A.fC(b,t.N,t.z)
s.H(0,"sid")
return l.bT(s,c,3,B.w,!0)}r=new A.e(new A.e(B.l,"slots"),a)
q=l.aA(0,d.h(0,a),r).h(0,"p")
p=new A.e(r,"p")
o=q instanceof A.cc
if(!o&&!s.b(q))l.m(p,"Expected a color property")
if(!(o&&q.a!=null))n=t.f.b(q)&&q.a5("k")&&q.a5("a")
else n=!0
if(n){s=l.at
if(s==null)s=l.at=A.B(t.N,t.A)
return s.kO(a,new A.iX(l,q,p))}m=A.fC(b,t.N,t.z)
m.H(0,"sid")
if(o){m.j(0,"k",q.b)
s=q.c
if(s!=null)m.j(0,"x",s)}else m.av(0,s.a(q))
return l.bT(m,p,3,B.w,!0)},
f8(e4,e5,e6,e7,e8,e9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8=this,d9=null,e0="d",e1="Path direction",e2="ks",e3="r"
t.h.a(e7)
if(e9>64)d8.m(e5,"Shape group nesting exceeds 64")
if(!t.j.b(e4))d8.m(e5,"Expected shape list")
s=d8.y
r=d8.id
if(r==null)r=d8.id=A.i([],t.eh)
if(e9===r.length)B.a.k(r,new A.C(A.i([],t.o),A.i([],t.Q)))
if(!(e9<r.length))return A.a(r,e9)
q=r[e9]
p=q.a
o=q.b
for(n=t.P,m=A.a7(p),l=m.i("p(1)"),m=m.i("eB<1>"),k=m.i("l.E"),j=t.r,i=e8==null,h=t.n,g=t.o,f=t.S,e=t.p3,d=t.f,c=e9+1,b=d9,a=0;a0=J.A(e4),a<a0.gl(e4);++a){a1=new A.e(e5,a)
d8.ar(1,a1)
a2=a0.h(e4,a)
if(!n.b(a2))d8.m(a1,"Expected object")
a3=a2.h(0,"ty")
a4=a2.h(0,"bm")
if(a4==null)a5=0
else a5=A.o(a4)?a4:d9
if(a5==null||a5<0||a5>16)d8.m(new A.e(a1,"bm"),"Blend mode "+A.K(a2.h(0,"bm")))
a6=J.n(a2.h(0,"hd"),!0)
switch(a3){case"tr":if(b!=null||a!==a0.gl(e4)-1)d8.m(a1,"Transform must be last and unique")
b=d8.dG(a2,a1,e7)
break
case"gr":d8.Y(a2,a1,B.bx)
if(!i){a0=a2.h(0,"nm")
a4=e8.d
B.a.k(a4,typeof a0=="string"?a0:"")}a0=a2.h(0,"it")
a2=a6?d9:e8
a7=d8.f8(a0,new A.e(a1,"it"),e6,e7,a2,c)
if(!i){a0=e8.d
if(0>=a0.length)return A.a(a0,-1)
a0.pop()}if(!a6){B.a.k(p,a7)
B.a.k(o,a7)}break
case"sh":d8.Y(a2,a1,B.bB)
if(a2.h(0,e0)!=null&&!J.n(a2.h(0,e0),1)&&!J.n(a2.h(0,e0),2)&&!J.n(a2.h(0,e0),3))d8.m(new A.e(a1,e0),e1)
if(a2.h(0,e2)==null)d8.m(new A.e(a1,e2),"Missing path data")
a8=e6.eq(a2.h(0,e2),new A.e(a1,e2))
if(J.n(a2.h(0,e0),3)&&!a8.f)a8=new A.ao(a8.c,a8.d,a8.e,!0)
if(!a6)B.a.k(p,new A.L(a8))
break
case"rc":case"el":d8.Y(a2,a1,B.bG)
if(a2.h(0,e0)!=null&&!J.n(a2.h(0,e0),1)&&!J.n(a2.h(0,e0),2)&&!J.n(a2.h(0,e0),3))d8.m(new A.e(a1,e0),e1)
a9=d8.bg(a2.h(0,"p"),new A.e(a1,"p"),2,B.r,!0)
b0=d8.bg(a2.h(0,"s"),new A.e(a1,"s"),2,B.r,!0)
b1=d8.S(a2.h(0,e3),new A.e(a1,e3),1,B.j)
d8.ar(8,a1)
if(!a6)B.a.k(p,new A.L(new A.aK(J.n(a3,"el"),J.n(a2.h(0,e0),3),a9,b0,b1)))
break
case"sr":d8.Y(a2,a1,B.bE)
b2=a2.h(0,"sy")
if(b2==null)b2=1
a0=J.aN(b2)
if(!a0.M(b2,1)&&!a0.M(b2,2))d8.m(new A.e(a1,"sy"),"PolyStar type "+A.K(b2))
if(a2.h(0,e0)!=null&&!J.n(a2.h(0,e0),1)&&!J.n(a2.h(0,e0),2)&&!J.n(a2.h(0,e0),3))d8.m(new A.e(a1,e0),e1)
b3=d8.S(a2.h(0,"pt"),new A.e(a1,"pt"),1,B.aA)
a9=d8.bg(a2.h(0,"p"),new A.e(a1,"p"),2,B.r,!0)
b4=d8.S(a2.h(0,e3),new A.e(a1,e3),1,B.j)
b5=d8.S(a2.h(0,"or"),new A.e(a1,"or"),1,B.j)
b6=d8.S(a2.h(0,"os"),new A.e(a1,"os"),1,B.j)
if(a0.M(b2,1))b7=a2.h(0,"ir")!=null?d8.S(a2.h(0,"ir"),new A.e(a1,"ir"),1,B.j):$.V()
else b7=d9
if(a0.M(b2,1))b8=a2.h(0,"is")!=null?d8.S(a2.h(0,"is"),new A.e(a1,"is"),1,B.j):$.V()
else b8=d9
d8.ar(12,a1)
if(!a6)B.a.k(p,new A.L(new A.bd(a0.M(b2,1),J.n(a2.h(0,e0),3),b3,a9,b4,b5,b6,b7,b8)))
break
case"rp":d8.Q=!0
d8.Y(a2,a1,B.bA)
if(!a6){if(a+1<a0.gl(e4))a0=a+2!==a0.gl(e4)||!d.b(a0.ga3(e4))||!J.n(J.O(a0.ga3(e4),"ty"),"tr")
else a0=!1
if(a0)d8.m(a1,"Repeater must follow its paints and precede the group transform")
d8.jq(a2,a1,p,o,d8.y-s)}break
case"rd":d8.Q=!0
d8.Y(a2,a1,B.bK)
if(a2.h(0,e3)==null)d8.m(new A.e(a1,e3),"Missing corner radius")
b1=d8.S(a2.h(0,e3),new A.e(a1,e3),1,B.j)
if(!a6){a0=b1.a
if(a0!=null){if(0>=a0.length)return A.a(a0,0)
a0=a0[0]===0}else a0=!1
a0=!a0}else a0=!1
if(a0)for(a0=d8.fj(p,a1),a2=a0.length,b9=0;b9<a0.length;a0.length===a2||(0,A.a9)(a0),++b9){c0=a0[b9]
c1=c0.a
if(c1 instanceof A.aK&&c1.b)continue
a4=!0
if(c1 instanceof A.ba)if(!(c1 instanceof A.bY))a4=c1 instanceof A.ao&&c1.e.length!==0
if(a4)d8.m(a1,"Round corners after a modifier or on a changing closure")
c0.a=new A.bY(c1,b1)}break
case"tm":d8.Y(a2,a1,B.bI)
c2=a2.h(0,"m")
if(c2==null)c2=1
a0=J.aN(c2)
if(!a0.M(c2,1)&&!a0.M(c2,2))d8.m(new A.e(a1,"m"),"Trim mode")
a4=A.i([],g)
c3=new A.c_(a4,d8.S(a2.h(0,"s"),new A.e(a1,"s"),1,B.j),d8.S(a2.h(0,"e"),new A.e(a1,"e"),1,B.x),d8.S(a2.h(0,"o"),new A.e(a1,"o"),1,B.j),a0.M(c2,2),A.B(f,e))
if(!a6){c4=d8.fj(p,a1)
a0=A.a7(c4)
B.a.av(a4,new A.au(c4,a0.i("I(1)").a(new A.iQ()),a0.i("au<1,I>")))
for(c5=0;c5<c4.length;++c5)c4[c5].a=new A.bf(c3,c5)}d8.ar(1,a1)
break
case"fl":case"st":case"gf":case"gs":d8.Y(a2,a1,B.bq)
a0=J.aN(a3)
c6=a0.M(a3,"st")||a0.M(a3,"gs")
if(c6)d8.z=!0
c7=c6?d8.iC(a2.h(0,e0),new A.e(a1,e0)):d9
c8=a2.h(0,e3)
if(c8==null)c8=1
a4=J.aN(c8)
if(!a4.M(c8,1)&&!a4.M(c8,2))d8.m(new A.e(a1,e3),"Fill rule")
c9=a2.h(0,"lc")
if(c9==null)d0=1
else d0=A.o(c9)?c9:d9
c9=a2.h(0,"lj")
if(c9==null)d1=1
else d1=A.o(c9)?c9:d9
if(d0==null||d0<1||d0>3||d1==null||d1<1||d1>3)d8.m(a1,"Stroke cap/join")
d2=d8.j8(a2.h(0,"c"),new A.e(a1,"c"),e7)
d3=a2.h(0,"o")==null?$.aP():d8.S(d8.bd(a2.h(0,"o"),e7,a1),new A.e(a1,"o"),1,B.x)
if(!c6&&a2.h(0,"w")==null)d4=$.d6()
else d4=a2.h(0,"w")==null?$.d6():d8.S(d8.bd(a2.h(0,"w"),e7,a1),new A.e(a1,"w"),1,B.ay)
if(!a6){d8.ar(p.length+2,a1)
a4=a4.M(c8,2)
c9=a2.h(0,"ml")
if(c9==null)c9=4
c9=d8.a7(c9,new A.e(a1,"ml"))
a0=a0.M(a3,"gf")||a0.M(a3,"gs")?d8.iV(a2,a1,e7):d9
d5=p.length
if(d5===1){if(0>=d5)return A.a(p,0)
d5=p[0]}else if(d5===0)d5=B.M
else{d5=A.ah(p,h)
d5.$flags=1
d5=d5}d6=c6?1:0
a4=a4?2:0
B.a.k(o,new A.al(d5,d2.a,d3,d4,d2.b,d6|a4|(d0&3)<<2|(d1&3)<<4,c9,a0,c7))
if(!i)e8.hJ(j.a(B.a.ga3(o)),a2)}else d8.ar(2,a1)
break
case"mm":d8.Y(a2,a1,B.bC)
a0=a2.h(0,"mm")
if(a0==null)c2=1
else c2=A.o(a0)?a0:d9
if(c2==null||c2<1||c2>5)d8.m(new A.e(a1,"mm"),"Shape op mm mode "+A.K(a2.h(0,"mm")))
if(!a6&&p.length!==0){d8.ar(p.length+1,a1)
d7=A.ah(new A.eB(p,l.a(new A.iR()),m),k)
B.a.n(p)
a0=d7.length
if(a0===1){if(c2!==3)B.a.k(p,B.a.gak(d7))}else if(a0>1)B.a.k(p,new A.L(new A.aZ(d7,c2)))}else d8.ar(1,a1)
break
default:d8.m(new A.e(a1,"ty"),"Shape op "+A.K(a3))}}n=b==null
m=n?$.bA():b
a7=new A.M(A.jz(p),A.lO(o),m)
B.a.n(p)
B.a.n(o)
if(e9===0)A.nj(a7)
else if(!i)e8.bI(a7,n?d9:a0.ga3(e4))
return a7},
iW(a,b,c,d,e){return this.f8(a,b,c,d,e,0)},
iC(a,b){var s,r,q,p,o,n,m,l,k=this
if(a==null)return null
if(!t.j.b(a))k.m(b,"Expected dash array")
s=A.i([],t.d)
for(r=t.P,q=null,p=0;o=J.A(a),p<o.gl(a);++p){n=new A.e(b,p)
o=o.h(a,p)
if(!r.b(o))k.m(new A.e(b,p),"Expected object")
k.Y(o,n,B.bH)
m=k.S(o.h(0,"v"),new A.e(n,"v"),1,B.j)
l=o.h(0,"n")
o=J.aN(l)
if(o.M(l,"o")){if(q!=null)k.m(n,"Duplicate dash offset")
q=m}else if(o.M(l,(s.length&1)===0?"d":"g"))B.a.k(s,m)
else k.m(new A.e(n,"n"),"Expected alternating dash/gap")}r=s.length
if(r===0)return null
if((r&1)===1)B.a.k(s,B.a.ga3(s))
return A.lL(s,q==null?$.V():q)},
iV(a,b,c){var s,r,q,p,o,n,m,l=this
t.P.a(a)
t.h.a(c)
s=l.aA(0,a.h(0,"g"),new A.e(b,"g"))
l.Y(s,new A.e(b,"g"),B.bL)
r=s.h(0,"p")
r=A.o(r)?r:null
if(r==null||r<=0)l.m(new A.e(new A.e(b,"g"),"p"),"Invalid gradient stop count")
q=l.jO(l.bd(s.h(0,"k"),c,b),new A.e(new A.e(b,"g"),"k"),-1,A.i([],t.t),new A.iP(l,r))
if(!J.n(a.h(0,"t"),1)&&!J.n(a.h(0,"t"),2))l.m(new A.e(b,"t"),"Gradient type")
p=l.bg(a.h(0,"s"),new A.e(b,"s"),2,B.r,!0)
o=l.bg(a.h(0,"e"),new A.e(b,"e"),2,B.r,!0)
n=J.n(a.h(0,"t"),2)
m=a.h(0,"h")==null?null:l.S(a.h(0,"h"),new A.e(b,"h"),1,B.j)
return A.lN(r,q,p,o,n,m,a.h(0,"a")==null?null:l.S(a.h(0,"a"),new A.e(b,"a"),1,B.j))},
bx(a,b,c,d,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null
t.bd.a(d)
t.hB.a(a1)
t.a5.a(a0)
if(a==null){s=f.dx
if(s!=null){r=d.length
if(r===1){if(0>=r)return A.a(d,0)
return s.bD(d[0],a2)}if(r===2){if(0>=r)return A.a(d,0)
q=d[0]
if(1>=r)return A.a(d,1)
return s.cS(q,d[1],a2)}if(r===3){if(0>=r)return A.a(d,0)
q=d[0]
if(1>=r)return A.a(d,1)
p=d[1]
if(2>=r)return A.a(d,2)
return s.cT(q,p,d[2],a2)}}if(a2){r=new Float32Array(A.by(d))
r=new A.F(r,e,2)}else r=A.q4(d)
return r}if(a instanceof A.cc){o=a.a
n=a.c
m=a.b}else{l=f.aA(0,a,b)
f.Y(l,b,B.aa)
o=l.h(0,"a")
n=l.h(0,"x")
m=l.h(0,"k")}if(o!=null){r=J.aN(o)
r=!r.M(o,0)&&!r.M(o,1)}else r=!1
if(r)f.m(new A.e(b,"a"),"Invalid animated flag")
if(n!=null&&!J.n(n,""))f.m(new A.e(b,"x"),"Expressions")
k=new A.e(b,"k")
r=t.j.b(m)
j=!1
if(r){q=J.A(m)
if(q.gac(m)){if(!(q.gZ(m) instanceof A.cb&&t.a8.a(q.gZ(m)).a!=null))q=t.f.b(q.gZ(m))&&J.O(q.gZ(m),"t")!=null
else q=!0
j=q}}if(!J.n(o,1)&&!j){if(a1==null&&c<=3){q=f.dx
if(q==null){q=A.jT()
f.dx=q
s=q}else s=q
if(r){r=J.A(m)
if(r.gl(m)<c)f.m(k,"Expected "+c+" components")
if(c===1){r=s.bD(f.aM(r.h(m,0),k,0),a2)
return r}else if(c===2){i=f.aM(r.h(m,0),k,0)
h=f.aM(r.h(m,1),k,1)
if(r.gl(m)>2&&f.a7(r.h(m,2),k)!==a4)f.m(k,"Non-planar component")
r=s.cS(i,h,a2)
return r}else{r=s.cT(f.aM(r.h(m,0),k,0),f.aM(r.h(m,1),k,1),f.aM(r.h(m,2),k,2),a2)
return r}}else{if(c!==1)f.m(k,"Expected "+c+" components")
r=s.bD(f.aM(m,k,0),a2)
return r}}g=f.cg(m,k,c,a4,a1,e,0,0)
return new A.F(g,e,a2?2:0)}if(!r||J.cy(m))f.m(k,"Expected keyframes")
return f.ih(m,k,c,a4,a3,a1,a0,a2)},
S(a,b,c,d){return this.bx(a,b,c,d,null,null,!1,!1,0)},
bg(a,b,c,d,e){return this.bx(a,b,c,d,null,null,!1,e,0)},
jO(a,b,c,d,e){return this.bx(a,b,c,d,null,e,!1,!1,0)},
bT(a,b,c,d,e){return this.bx(a,b,c,d,null,null,e,!1,0)},
jQ(a,b,c,d,e,f){return this.bx(a,b,c,d,e,f,!1,!1,0)},
jP(a,b,c,d,e){return this.bx(a,b,c,d,null,null,!1,!1,e)},
cu(a,b,c,d){var s
A.j(c)
if(b==null)return new Float32Array(c)
if(c!==d){s=a.a
s.toString
this.m(s,"Morph topology/component count changes")}return b},
cg(a,b,c,d,e,f,g,h){var s,r,q,p,o,n=this
t.hB.a(e)
if(e!=null)return e.$5(a,b,f,g,h)
if(f==null)s=new Float32Array(c)
else s=f
if(t.j.b(a)){r=J.A(a)
if(r.gl(a)<c)n.m(b,"Expected "+c+" components")
for(q=0;q<c;++q){p=g+q
o=n.aM(r.h(a,q),b,q)
s.$flags&2&&A.d(s)
if(!(p>=0&&p<s.length))return A.a(s,p)
s[p]=o}if(c===2&&r.gl(a)>2&&n.a7(r.h(a,2),b)!==d)n.m(b,"Non-planar component")}else{if(c!==1)n.m(b,"Expected "+c+" components")
r=n.aM(a,b,0)
s.$flags&2&&A.d(s)
if(!(g>=0&&g<s.length))return A.a(s,g)
s[g]=r}return s},
ih(i4,i5,i6,i7,i8,i9,j0,j1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8=this,h9=null,i0="e",i1="Missing terminal keyframe",i2="Expected object",i3=t.j
i3.a(i4)
t.hB.a(i9)
t.a5.a(j0)
s=J.aH(i4)
r=s.ga3(i4)
if(r instanceof A.cb){if(r.c!=null&&!J.n(r.d,1))h8.m(new A.e(new A.e(i5,s.gl(i4)-1),i0),i1)}else if(t.P.b(r)&&r.h(0,i0)!=null&&!J.n(r.h(0,"h"),1))h8.m(new A.e(new A.e(i5,s.gl(i4)-1),i0),i1)
q=s.gl(i4)
p=h8.fr
if(p==null||p.length<q){o=Math.max(16,q)
p=h8.fr=new Float64Array(o)}n=h8.fx
m=q*3
if(n==null||n.length<m){o=Math.max(48,m)
n=h8.fx=new Int32Array(o)}for(o=s.gG(i4),l=t.P,k=0;o.u();){j=o.gB()
if(j instanceof A.cb){if(j.c!=null)++k}else if(l.b(j))k=j.h(0,i0)!=null?k+1:k}i=A.bu()
h=A.bu()
g=A.bu()
f=A.bu()
e=A.bu()
for(o=2*q,d=n.$flags|0,c=q-1,b=p.$flags|0,a=p.length,a0=q+k,a1=h8.b.d,a2=i6===2,a3=t.S,a4=t.K,a5=q,a6=h9,a7=!1,a8=0,a9=!1,b0=!0,b1=0,b2=0,b3=0;b3<s.gl(i4);++b3){b4=new A.e(i5,b3)
b5=s.h(i4,b3)
if(b5 instanceof A.cb){b6=b5.w
b7=b5.r
b8=b5.a
b9=b5.b
c0=b5.c
c1=b5.d
c2=b5.f
c3=b5.e}else{if(!l.b(b5))h8.m(b4,i2)
h8.Y(b5,b4,B.bt)
b6=b5.h(0,"to")
b7=b5.h(0,"ti")
b8=b5.h(0,"t")
b9=b5.h(0,"s")
c0=b5.h(0,i0)
c1=b5.h(0,"h")
c2=b5.h(0,"o")
c3=b5.h(0,"i")}c4=b6==null
c5=!c4
if(c5){c6=h8.h8(b6,"to",i6,b4,a6,b3*4,q)
if(c6!=null){a6=c6
a7=!0}}c7=b7==null
if(!c7){c6=h8.h8(b7,"ti",i6,b4,a6,b3*4+2,q)
if(c6!=null){a6=c6
a7=!0}}if(c4!==c7)h8.m(b4,"Incomplete spatial tangents")
c8=h8.ef(b8,b4,"t")
c4=b3===0
if(!c4){c7=b3-1
if(!(c7>=0&&c7<a))return A.a(p,c7)
c7=c8<=p[c7]}else c7=!1
if(c7)h8.m(b4,"Keyframe times must increase")
b&2&&A.d(p)
if(!(b3<a))return A.a(p,b3)
p[b3]=c8
if(c4){if(b9==null)h8.m(b4,"Missing initial keyframe value")
c9=h8.cg(b9,new A.e(b4,"s"),i6,i7,i9,h9,0,0)
if(g.b!==g)A.k(A.fB(""))
g.b=c9
if(f.b!==f)A.k(A.fB(""))
c4=f.b=c9.length
if(a1)c7=c4>=32
else c7=!1
if(c7)c4=(c4+3&4294967292)>>>0
if(e.b!==e)A.k(A.fB(""))
e.b=c4
c4=a0*c4
if(h.b!==h)A.k(A.fB(""))
h.b=c4
c4=h8.fP(c4)
if(i.b!==i)A.k(A.fB(""))
i.b=c4
c7=f.b
if(c7===f)A.k(A.v(""))
B.e.v(c4,0,c7,c9)
c4=e.b
if(c4===e)A.k(A.v(""))
c7=f.b
if(c7===f)A.k(A.v(""))
if(typeof c4!=="number")return c4.ai()
if(typeof c7!=="number")return A.P(c7)
if(c4>c7){d0=i.b
if(d0===i)A.k(A.v(""))
J.dO(d0,c7,c4,0)}}else{c4=e.b
if(c4===e)A.k(A.v(""))
if(typeof c4!=="number")return A.P(c4)
d1=b3*c4
if(b9==null){c4=i.b
if(c4===i)A.k(A.v(""))
c7=f.b
if(c7===f)A.k(A.v(""))
if(typeof c7!=="number")return A.P(c7)
J.lg(c4,d1,d1+c7,c4,a8)}else{c4=i.b
if(c4===i)A.k(A.v(""))
c7=f.b
if(c7===f)A.k(A.v(""))
h8.cg(b9,new A.e(b4,"s"),i6,i7,i9,c4,d1,c7)}c4=e.b
if(c4===e)A.k(A.v(""))
c7=f.b
if(c7===f)A.k(A.v(""))
if(typeof c4!=="number")return c4.ai()
if(typeof c7!=="number")return A.P(c7)
if(c4>c7){d0=i.b
if(d0===i)A.k(A.v(""))
J.dO(d0,d1+c7,d1+c4,0)}}d2=J.n(c1,1)
d3=(d2?1:0)|8
if(c5)d3|=4
c4=e.b
if(c4===e)A.k(A.v(""))
if(typeof c4!=="number")return A.P(c4)
a8=b3*c4
if(c0!=null){d4=a5+1
d1=a5*c4
c4=i.b
if(c4===i)A.k(A.v(""))
c5=f.b
if(c5===f)A.k(A.v(""))
h8.cg(c0,new A.e(b4,i0),i6,i7,i9,c4,d1,c5)
c4=e.b
if(c4===e)A.k(A.v(""))
c5=f.b
if(c5===f)A.k(A.v(""))
if(typeof c4!=="number")return c4.ai()
if(typeof c5!=="number")return A.P(c5)
if(c4>c5){c7=i.b
if(c7===i)A.k(A.v(""))
J.dO(c7,d1+c5,d1+c4,0)}B.f.j(n,q+b3,d1)
d3=(d3|2)>>>0
a8=d1
a5=d4}else{c5=Math.min(b3+1,c)
B.f.j(n,q+b3,c5*c4)}c4=o+b3
d&2&&A.d(n)
c5=n.length
if(!(c4>=0&&c4<c5))return A.a(n,c4)
n[c4]=0
if(!d2&&c2!=null&&c3!=null){if(c2 instanceof A.b5){d5=c2.a
d6=c2.b}else{if(!l.b(c2))h8.m(new A.e(b4,"o"),i2)
d5=c2.h(0,"x")
d6=c2.h(0,"y")}if(c3 instanceof A.b5){d7=c3.a
d8=c3.b}else{if(!l.b(c3))h8.m(new A.e(b4,"i"),i2)
d7=c3.h(0,"x")
d8=c3.h(0,"y")}d9=h8.ci(d5,b4)
e0=h8.ci(d6,b4)
e1=h8.ci(d7,b4)
e2=h8.ci(d8,b4)
e3=Math.max(Math.max(d9,e0),Math.max(e1,e2))
c7=!1
if(e3!==1){d0=f.b
if(d0===f)A.k(A.v(""))
if(e3!==d0)c7=!(a2&&e3===3)}if(c7)h8.m(b4,"Easing component count")
c7=!0
if(d9===1||d9===e3)if(e0===1||e0===e3)if(e1===1||e1===e3)c7=!(e2===1||e2===e3)
if(c7)h8.m(b4,"Easing component mismatch")
if(i8){c7=f.b
if(c7===f)A.k(A.v(""))}else{c7=f.b
if(c7===f)A.k(A.v(""))
c7=Math.min(A.kz(c7),1)}e4=Math.min(A.kz(c7),e3)
e5=h8.dy
if(e5==null||e5.length<e4*4){c7=Math.max(8,e4*4)
e5=h8.dy=new Float64Array(c7)}for(c7=e5.$flags|0,d0=i3.b(d8),e6=i3.b(d7),e7=i3.b(d6),e8=i3.b(d5),e9=0;e9<e4;++e9){if(e8){f0=J.A(d5)
f0=f0.h(d5,f0.gl(d5)===1?0:e9)}else f0=d5
f1=B.d.L(A.dD(f0),0,1)
if(e7){f0=J.A(d6)
f0=f0.h(d6,f0.gl(d6)===1?0:e9)}else f0=d6
A.dD(f0)
if(e6){f2=J.A(d7)
f2=f2.h(d7,f2.gl(d7)===1?0:e9)}else f2=d7
f3=B.d.L(A.dD(f2),0,1)
if(d0){f2=J.A(d8)
f2=f2.h(d8,f2.gl(d8)===1?0:e9)}else f2=d8
A.dD(f2)
f4=e9*4
c7&2&&A.d(e5)
f5=e5.length
if(!(f4<f5))return A.a(e5,f4)
e5[f4]=f1
f6=f4+1
if(!(f6<f5))return A.a(e5,f6)
e5[f6]=f0
f6=f4+2
if(!(f6<f5))return A.a(e5,f6)
e5[f6]=f3
f6=f4+3
if(!(f6<f5))return A.a(e5,f6)
e5[f6]=f2
if(f1!==f0||f3!==f2)d3=(d3&4294967287)>>>0}if((d3&8)===0){if(e4>1){c7=e5.length
e9=1
for(;;){if(!(e9<e4)){f7=!0
break}f4=e9*4
if(!(f4<c7))return A.a(e5,f4)
d0=e5[f4]
if(0>=c7)return A.a(e5,0)
e6=!0
if(d0===e5[0]){d0=f4+1
if(!(d0<c7))return A.a(e5,d0)
d0=e5[d0]
if(1>=c7)return A.a(e5,1)
if(d0===e5[1]){d0=f4+2
if(!(d0<c7))return A.a(e5,d0)
d0=e5[d0]
if(2>=c7)return A.a(e5,2)
if(d0===e5[2]){d0=f4+3
if(!(d0<c7))return A.a(e5,d0)
d0=e5[d0]
if(3>=c7)return A.a(e5,3)
d0=d0!==e5[3]}else d0=e6}else d0=e6}else d0=e6
if(d0){f7=!1
break}++e9}if(f7)e4=1}for(c7=e5.length,e9=0;e9<e4;++e9){d0=e9*4
e6=d0+1
if(!(e6<c7))return A.a(e5,e6)
f8=e5[e6]
d0+=3
if(!(d0<c7))return A.a(e5,d0)
f9=e5[d0]
if(!isFinite(f8)||Math.abs(f8)>1e15||!isFinite(f9)||Math.abs(f9)>1e15)b0=!1}g0=h8.cy
if(g0==null){d0=new Float64Array(64)
g0=h8.cy=new A.h2(new A.dT(d0),A.B(a3,a4),new DataView(new ArrayBuffer(8)))}if(e4===1){if(0>=c7)return A.a(e5,0)
d0=e5[0]
if(1>=c7)return A.a(e5,1)
e6=e5[1]
if(2>=c7)return A.a(e5,2)
e7=e5[2]
if(3>=c7)return A.a(e5,3)
g1=g0.hD(d0,e6,e7,e5[3])}else g1=g0.hb(e5,e4*4)
n[c4]=g1
d3=(d3|e4<<4)>>>0
if(e4>b1)b1=e4
if(g1>b2)b2=g1
a9=!0}}if(!(b3<c5))return A.a(n,b3)
n[b3]=d3}if(q===1){i3=g.a0()
return new A.F(i3,h9,j1?2:0)}if(!a7){g2=j0==null?h9:j0.$0()
if(g2==null)g2=!0
for(i3=n.length,g3=!1,b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
d&2&&A.d(n)
n[b3]=(s&4294967291)>>>0
if(b3<c&&(n[b3]&1)===0){g4=!1
if(g2){s=e.b
if(s===e)A.k(A.v(""))
if(typeof s!=="number")return A.P(s)
g5=b3*s
s=q+b3
if(!(s<i3))return A.a(n,s)
g6=n[s]
g7=0
for(;;){s=f.b
if(s===f)A.k(A.v(""))
if(typeof s!=="number")return A.P(s)
if(!(g7<s)){g4=!0
break}s=i.b
if(s===i)A.k(A.v(""))
s=J.O(s,g5+g7)
l=i.b
if(l===i)A.k(A.v(""))
if(s!==J.O(l,g6+g7))break;++g7}}if(g4)n[b3]=(n[b3]|1)>>>0
else g3=!0}}if(!g3){for(b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
d&2&&A.d(n)
n[b3]=s&15
s=o+b3
if(!(s>=0&&s<i3))return A.a(n,s)
n[s]=0}a9=!1
b0=!0
b1=0
b2=0}a6=h9}g8=k===0&&b1<16&&B.b.K(b2,2)<8388608
if(g8){for(i3=n.length,b3=0;b3<q;++b3){if(!(b3<i3))return A.a(n,b3)
s=n[b3]
l=o+b3
if(!(l>=0&&l<i3))return A.a(n,l)
l=B.b.K(n[l],2)
d&2&&A.d(n)
n[b3]=(s&255|l<<8)>>>0}g9=q}else g9=m
h0=a9?h8.cy.a:$.hv()
h1=h8.db
if(h1==null)h1=h8.db=A.nl(h0)
h2=h1.hd(p,q)
i3=h.a0()
if(typeof i3!=="number")return i3.b2()
h3=i3>=512
if(h3)h4=0
else{i3=i.a0()
s=h.a0()
if(a1){o=f.a0()
if(typeof o!=="number")return o.b2()
o=o>=32}else o=!1
h4=h1.he(i3,s,o)}h5=h1.ha(n,g9)
h6=a6!=null?h1.hc(a6,q*4):-1
h7=A.lt(i.a0(),0,h.a0())
i3=h3?h1.hI(i.a0()):h1.a
s=f.a0()
s=A.hO(i3,g8,q,b0,h5,a1,e.a0(),h6,h2,h.a0(),h4,h7,s)
i3=a1?1:0
return new A.F(h9,s,i3|(j1?2:0))},
h8(a,b,c,d,e,f,g){var s,r,q,p,o,n,m=this
if(!t.j.b(a)||J.aa(a)<2)m.m(new A.e(d,b),"Invalid spatial tangent")
if(c!==2&&J.oN(a,new A.j_()))m.m(new A.e(d,b),"Spatial tangent on non-position")
s=J.A(a)
r=m.c1(s.h(a,0),d)
q=m.c1(s.h(a,1),d)
if(r===0&&q===0)return null
if(e==null){p=g*4
o=m.go
if(o==null||o.length<p){s=Math.max(64,p)
o=new Float32Array(s)
m.go=o}else B.e.aw(o,0,p,0)}else o=e
o.$flags&2&&A.d(o)
s=o.length
if(!(f<s))return A.a(o,f)
o[f]=r
n=f+1
if(!(n<s))return A.a(o,n)
o[n]=q
return o},
ci(a,b){var s,r
if(!t.j.b(a)){this.a7(a,b)
return 1}for(s=J.aH(a),r=s.gG(a);r.u();)this.a7(r.gB(),b)
return s.gl(a)}}
A.j0.prototype={
$1(a){var s,r,q
t.C.a(a)
s=a.go
if(s===$){if(a.Q===0){r=a.f
r=r==null?null:r.ge8()
q=r===!0}else q=!0
a.go!==$&&A.b0()
s=a.go=q}return s},
$S:16}
A.j1.prototype={
$1(a){var s=this
return t.C.a(a).c3(s.a,s.b,s.d,s.c)},
$S:16}
A.iN.prototype={
$2$dimensions(a,b){var s,r,q=this,p=new A.e(new A.e(q.b,"ef"),a),o=q.a,n=o.aA(0,J.O(q.c,a),p)
o.Y(n,p,B.a9)
s=n.h(0,"ty")
r=q.d
if(!(a>=0&&a<r.length))return A.a(r,a)
if(!J.n(s,r[a])||n.h(0,"v")==null)o.m(p,"Invalid effect parameter")
return o.S(n.h(0,"v"),new A.e(p,"v"),b,A.i([],t.t))},
$1(a){return this.$2$dimensions(a,1)},
$S:29}
A.iO.prototype={
$2(a,b){var s,r=this.b.$1(a)
if(r.a!=null){s=r.q(0)
if(0>=s.length)return A.a(s,0)
s=s[0]!==b}else s=!0
if(s)this.a.m(new A.e(new A.e(new A.e(this.c,"ef"),a),"v"),"Unsupported effect parameter value")},
$S:7}
A.iL.prototype={
$1(a){return J.n(J.O(a,"ind"),this.a)},
$S:8}
A.iM.prototype={
$1(a){return J.n(J.O(a,"ind"),this.a)},
$S:8}
A.iS.prototype={
$2(a,b){var s=this.a,r=this.c,q=s.S(this.b.h(0,a),new A.e(r,a),1,A.i([b],t.t))
if(q.a==null)s.m(new A.e(r,a),"Animated Inner Shadow")
s=q.q(0)
if(0>=s.length)return A.a(s,0)
return s[0]},
$S:32}
A.iV.prototype={
$5(c0,c1,c2,c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this,b6="Number exceeds float32 range",b7="Invalid path topology",b8=t.j,b9=!1
if(b8.b(c0)){s=J.A(c0)
if(s.gl(c0)===1)b9=s.gZ(c0) instanceof A.ca||t.f.b(s.gZ(c0))}if(b9)c0=J.lf(c0)
b9=c0 instanceof A.ca
if(b9){r=c0.a
q=c0.b
p=c0.c
o=c0.d}else{s=b5.b
n=s.aA(0,c0,c1)
s.Y(n,c1,B.br)
r=n.h(0,"c")
q=n.h(0,"v")
p=n.h(0,"i")
o=n.h(0,"o")}if(!A.bg(r))b5.b.m(new A.e(c1,"c"),"Expected closed flag")
s=b5.a
m=s.b
if(m==null){s.b=r
m=r}if(r!==m)s.c=!0
m=c1.a
l=m==null?null:m.b
if(A.o(l))m=s.c||s.a!=null
else m=!1
if(m){m=b5.c
k=m instanceof A.cc?b8.a(m.b):b8.a(J.O(m,"k"))
j=s.a
if(j==null){m=J.aa(k)*2
i=s.a=new Uint8Array(m)
s=s.b
s.toString
h=s?1:2
for(g=0;g<l;++g){s=g*2
if(!(s<m))return A.a(i,s)
i[s]=h}if(c1.b==="e"){s=l*2
if(!(s>=0&&s<m))return A.a(i,s)
i[s]=h}j=i}s=c1.b==="e"?1:0
s=l*2+s
m=r?1:2
j.$flags&2&&A.d(j)
if(!(s>=0&&s<j.length))return A.a(j,s)
j[s]=m}if(b9&&c0.z>=0){f=c0.z
b8=b5.b
e=b8.cu(c1,c2,f*6,c4)
b9=c0.e
b9.toString
s=c0.r
s.toString
d=c0.x
c=c0.f
b=c0.w
a=c0.y
for(m=b9.length,a0=s.length,a1=d.length,a2=0;a2<f;++a2){a3=a2*2
a4=c3+a2*6
a5=c+a3
if(!(a5<m))return A.a(b9,a5)
a6=b9[a5];++a5
if(!(a5<m))return A.a(b9,a5)
a7=b9[a5]
a5=b+a3
if(!(a5<a0))return A.a(s,a5)
a8=s[a5];++a5
if(!(a5<a0))return A.a(s,a5)
a9=s[a5]
a5=a+a3
if(!(a5<a1))return A.a(d,a5)
b0=d[a5];++a5
if(!(a5<a1))return A.a(d,a5)
b1=d[a5]
if(!isFinite(a6)||!isFinite(a7)||!isFinite(a8)||!isFinite(a9)||!isFinite(b0)||!isFinite(b1))b8.m(c1,b6)
e.$flags&2&&A.d(e)
a5=e.length
if(!(a4>=0&&a4<a5))return A.a(e,a4)
e[a4]=a6
b2=a4+1
if(!(b2<a5))return A.a(e,b2)
e[b2]=a7
b2=a4+2
if(!(b2<a5))return A.a(e,b2)
e[b2]=a8
b2=a4+3
if(!(b2<a5))return A.a(e,b2)
e[b2]=a9
b2=a4+4
if(!(b2<a5))return A.a(e,b2)
e[b2]=b0
b2=a4+5
if(!(b2<a5))return A.a(e,b2)
e[b2]=b1}return e}if(q instanceof A.aE&&p instanceof A.aE&&o instanceof A.aE){f=q.c
if(f!==p.c||f!==o.c)b5.b.m(c1,b7)
b8=b5.b
e=b8.cu(c1,c2,f*6,c4)
b3=q.a
b4=p.a
d=o.a
c=q.b
b=p.b
a=o.b
for(b9=b3.length,s=b4.length,m=d.length,a2=0;a2<f;++a2){a3=a2*2
a4=c3+a2*6
a0=c+a3
if(!(a0<b9))return A.a(b3,a0)
a6=b3[a0];++a0
if(!(a0<b9))return A.a(b3,a0)
a7=b3[a0]
a0=b+a3
if(!(a0<s))return A.a(b4,a0)
a8=b4[a0];++a0
if(!(a0<s))return A.a(b4,a0)
a9=b4[a0]
a0=a+a3
if(!(a0<m))return A.a(d,a0)
b0=d[a0];++a0
if(!(a0<m))return A.a(d,a0)
b1=d[a0]
if(!isFinite(a6)||!isFinite(a7)||!isFinite(a8)||!isFinite(a9)||!isFinite(b0)||!isFinite(b1))b8.m(c1,b6)
e.$flags&2&&A.d(e)
a0=e.length
if(!(a4>=0&&a4<a0))return A.a(e,a4)
e[a4]=a6
a1=a4+1
if(!(a1<a0))return A.a(e,a1)
e[a1]=a7
a1=a4+2
if(!(a1<a0))return A.a(e,a1)
e[a1]=a8
a1=a4+3
if(!(a1<a0))return A.a(e,a1)
e[a1]=a9
a1=a4+4
if(!(a1<a0))return A.a(e,a1)
e[a1]=b0
a1=a4+5
if(!(a1<a0))return A.a(e,a1)
e[a1]=b1}return e}b9=!0
if(b8.b(q))if(b8.b(p))if(b8.b(o)){b8=J.A(q)
b8=b8.gl(q)!==J.aa(p)||b8.gl(q)!==J.aa(o)}else b8=b9
else b8=b9
else b8=b9
if(b8)b5.b.m(c1,b7)
b8=J.A(q)
b9=b5.b
e=b9.cu(c1,c2,b8.gl(q)*6,c4)
for(a2=0;a2<b8.gl(q);++a2){a4=c3+a2*6
b9.dO(b8.h(q,a2),c1,e,a4)
b9.dO(J.O(p,a2),c1,e,a4+2)
b9.dO(J.O(o,a2),c1,e,a4+4)}return e},
$S:17}
A.iU.prototype={
$0(){return!this.a.c},
$S:34}
A.iW.prototype={
$1(a){return this.a.c1(a,this.b)},
$S:18}
A.iT.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j=this,i=t.u
for(s=J.bm(i.a(a)),r=j.a,q=j.c,p=j.b,o=j.d,n=t.n,m=t.o,l=t.j;s.u();){k=s.gB()
if(!p.k(0,k))continue
r.ar(1,q)
if(k instanceof A.L)B.a.k(o,k)
if(k instanceof A.M){k=k.a
j.$1(l.b(k)?i.a(k):A.i([n.a(k)],m))}}},
$S:19}
A.iX.prototype={
$0(){return this.a.bT(this.b,this.c,3,B.w,!0)},
$S:37}
A.iQ.prototype={
$1(a){return t.kx.a(a).a},
$S:38}
A.iR.prototype={
$1(a){t.n.a(a)
return!(a instanceof A.M)||a.gkz()},
$S:2}
A.iZ.prototype={
$1(a){var s,r,q,p,o
t.u.a(a)
for(s=this.a,r=0;r<a.length;++r){q=a[r]
if(q instanceof A.L){p=q.a
while(p instanceof A.L)p=p.a
B.a.j(a,r,p)
q=p}o=s.b
if(o===s)A.k(A.v(""))
o.$1(q)}},
$S:19}
A.iY.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.n.a(a)
A:{s=a instanceof A.M
r=s?a:null
if(s){s=r.d
if((s&64)!==0)return
r.d=s|64
s=h.b
r.ep(s.a0())
q=r.b
p=t.p
o=t.j.b(q)
n=t.R
m=0
for(;;){if(!(m<(o?q.length:1)))break
if(o){n.a(q)
if(!(m<q.length))return A.a(q,m)
l=q[m]}else{p.a(q)
l=q}if(l instanceof A.al){k=s.b
if(k===s)A.k(A.v(""))
l.ep(k)}else if(l instanceof A.M){k=s.b
if(k===s)A.k(A.v(""))
k.$1(l)}++m}break A}s=a instanceof A.aZ
j=s?a:null
if(s){s=h.a
q=s.a
if((q==null?s.a=new A.aU(t.gF):q).k(0,j))h.c.$1(j.a)
break A}s=a instanceof A.bf
i=s?a:null
if(s){s=h.a
q=s.a
s=q==null?s.a=new A.aU(t.gF):q
q=i.a
if(s.k(0,q))h.c.$1(q.a)}}},
$S:40}
A.iP.prototype={
$5(a,b,c,d,e){var s,r,q,p,o,n,m=this
if(t.j.b(a)){s=J.A(a)
r=m.b*4
s=s.gl(a)<r||(s.gl(a)-r&1)===1}else s=!0
if(s)m.a.m(b,"Invalid gradient stops")
s=m.a
r=J.A(a)
q=s.cu(b,c,r.gl(a),e)
for(p=0;p<r.gl(a);++p){o=d+p
n=s.aM(r.h(a,p),b,p)
q.$flags&2&&A.d(q)
if(!(o>=0&&o<q.length))return A.a(q,o)
q[o]=n}A.nV(q,d,m.b)
return q},
$S:17}
A.j_.prototype={
$1(a){return!J.n(a,0)},
$S:8}
A.j5.prototype={
dN(a,b,c,d,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
t.ez.a(d)
t.ja.a(a0)
s=t.P
if(s.b(a)){r=a.h(0,"x")
if(typeof r=="string"&&r.length!==0){if(a1){q=$.mo()
q=q.b.test(r)}else q=!1
if(q)return
for(q=d.length,p=c,o=0;o<q;++o){n=d[o]
p=A.o(n)?new A.e(p,n):new A.e(p,A.E(n))}if(e.ju(a,r,b,p,a0==null?new A.aU(t.gF):a0))return}for(q=a.gap(),q=q.gG(q),m=e.a.b.e===B.q,l=t.j,k=t.jv;q.u();){j=q.gB()
if(j!=="k")i=m&&d.length===0&&B.ab.ah(0,j)
else i=!0
if(i)continue
h=a.h(0,j)
if(!s.b(h))i=!l.b(h)||k.b(h)
else i=!1
if(i)continue
B.a.k(d,j)
e.dN(h,b,c,d,a0,j==="ks"&&J.n(a.h(0,"ty"),"sh"))
if(0>=d.length)return A.a(d,-1)
d.pop()}}else{q=t.j
if(q.b(a)&&!t.jv.b(a)){g=e.a.b.e===B.q&&d.length===1&&B.a.gak(d)==="ef"
for(m=J.A(a),l=t.jv,f=0;f<m.gl(a);++f){h=m.h(a,f)
if(g&&s.b(h)&&A.o(h.h(0,"ty"))&&A.nU(h)==null)continue
if(!s.b(h))k=!q.b(h)||l.b(h)
else k=!1
if(k)continue
B.a.k(d,f)
e.h5(h,b,c,d,a0)
if(0>=d.length)return A.a(d,-1)
d.pop()}}}},
jX(a,b,c,d){return this.dN(a,b,c,d,null,!1)},
h5(a,b,c,d,e){return this.dN(a,b,c,d,e,!1)},
ju(a,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=null
t.P.a(a)
t.in.a(a3)
if(!a3.k(0,a))c.a.m(a2,"Cyclic expression reference")
try{i=$.oG()
if(i.b.test(a0)){a.H(0,"x")
return!0}s=new A.e(a2,"x")
r=$.oE().hB(a0)
if(r==null)c.a.m(s,"Unsupported expression syntax")
q=a1
p=null
i=$.mp()
h=r.b
if(1>=h.length)return A.a(h,1)
h=h[1]
h.toString
h=i.h9(0,h)
h=new A.dn(h.a,h.b,h.c)
i=t.j
g=t.I
f=c.a
while(h.u()){e=h.d
o=e==null?g.a(e):e
d=o.b
if(1>=d.length)return A.a(d,1)
d=d[1]
d.toString
n=d
d=$.oF()
m=d.b.test(n)?B.B.bY('"'+n+'"',b):n
p=c.dJ(q,"nm",A.E(m))
if(p==null)f.m(s,"Missing/ambiguous content reference")
q=i.a(i.b(p.h(0,"it"))?p.h(0,"it"):B.L)}l=null
i=r.b
if(2>=i.length)return A.a(i,2)
switch(i[2]){case"transform.scale":i=c.dJ(q,"ty","tr")
l=i==null?b:i.h(0,"s")
break
case"transform.rotation":i=c.dJ(q,"ty","tr")
l=i==null?b:i.h(0,"r")
break
default:i=p
l=i==null?b:i.h(0,"o")
break}k=l
j=f.aA(0,k,s)
if(j===a){a.H(0,"x")
return!0}c.h5(j,a1,s,A.i([],t.G),a3)
a.n(0)
a.av(0,j)
return!1}finally{a3.H(0,a)}},
dJ(a,b,c){var s,r,q,p
for(s=J.bm(a),r=t.P,q=null;s.u();){p=s.gB()
if(!r.b(p)||!J.n(p.h(0,b),c))continue
if(q!=null)return null
q=p}return q}}
A.jS.prototype={
eq(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(a instanceof A.cc)return h.a.dr(a,b)
m=h.a
s=m.aA(0,a,b)
l=h.d
k=l.h(0,s)
if(k!=null)return k
j=s.h(0,"x")
r=typeof j=="string"?$.mo().hB(j):null
if(r==null){m=m.dr(s,b)
l.j(0,s,m)
return m}q=new A.e(b,"x")
m.Y(s,b,B.aa)
if(s.h(0,"a")!=null&&!J.n(s.h(0,"a"),0)&&!J.n(s.h(0,"a"),1))m.m(new A.e(b,"a"),"Invalid animated flag")
i=h.e
if(!i.k(0,s))m.m(q,"Cyclic path reference")
try{p=null
o=null
n=h.jI(r,q)
p=n.a
o=n.b
m=h.eq(p,o)
l.j(0,s,m)
return m}finally{i.H(0,s)}},
jI(a,b){var s,r,q,p,o,n,m,l,k,j=this,i=a.b
if(1>=i.length)return A.a(i,1)
s=i[1]
s.toString
r=j.fk(j.b,s,j.c,b,"layer")
q=r.a
if(!J.n(q.h(0,"ty"),4))j.a.m(b,"VectorPath reference needs a shape layer")
p=q.h(0,"shapes")
o=new A.e(r.b,"shapes")
s=$.mp()
if(2>=i.length)return A.a(i,2)
i=i[2]
i.toString
i=s.h9(0,i)
i=new A.dn(i.a,i.b,i.c)
s=t.I
while(i.u()){n=i.d
m=(n==null?s.a(n):n).b
if(1>=m.length)return A.a(m,1)
m=m[1]
m.toString
l=j.fk(p,m,o,b,"content")
q=l.a
o=l.b
p=J.n(q.h(0,"ty"),"gr")?q.h(0,"it"):null
if(p!=null)o=new A.e(o,"it")}k=q.h(0,"ks")
if(!J.n(q.h(0,"ty"),"sh")||!t.P.b(k))j.a.m(b,"VectorPath reference needs a B\xe9zier path")
return new A.C(k,new A.e(o,"ks"))},
fk(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(t.j.b(a)){for(s=J.A(a),r=t.P,q=this.a,p="Ambiguous "+e+" reference: "+b,o=null,n=0,m=0;m<s.gl(a);++m){l=s.h(a,m)
if(r.b(l)&&J.n(l.h(0,"nm"),b)){if(o!=null)q.m(d,p)
n=m
o=l}}if(o!=null)return new A.C(o,new A.e(c,n))}this.a.m(d,"Missing "+e+" reference: "+b)}}
A.j6.prototype={
ku(a){var s,r,q,p,o,n,m=this,l=m.cy,k=l.length,j=k-1
if(0>=k)return A.a(l,0)
if(!(a<l[0])){if(!(j>=0))return A.a(l,j)
s=a>=l[j]}else s=!0
if(s)return-1
r=m.dy
if(r<j&&a>=l[r]&&a<l[r+1])return r
s=r+1
q=!1
if(s<j)if(a>=l[s]){q=r+2
if(!(q<k))return A.a(l,q)
q=a<l[q]}if(q)return m.dy=s
p=j-1
for(o=0;o<=p;){n=o+p>>>1
if(!(n<k))return A.a(l,n)
if(a<l[n])p=n-1
else{o=n+1
if(!(o<k))return A.a(l,o)
if(!(a>=l[o]))return m.dy=n}}return-1},
dc(b6,b7,b8,b9,c0,c1,c2,c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1=this,b2=c4.b,b3=c4.c,b4=b6*6,b5=b2.length
if(!(b6>=0&&b6<b5))return A.a(b2,b6)
if(b2[b6]===b3)return b4
s=b1.b
if(!(b6<s.length))return A.a(s,b6)
r=s[b6]
s=r<0
if(!s){if(!(r>=0&&r<b5))return A.a(b2,r)
b5=b2[r]===b3}else b5=!0
if(b5){q=c4.a
if(s){p=c3
o=c2
n=c1
m=c0
l=b9
k=b8}else{j=r*6
b5=q.length
if(!(j>=0&&j<b5))return A.a(q,j)
k=q[j]
s=j+1
if(!(s<b5))return A.a(q,s)
l=q[s]
s=j+2
if(!(s<b5))return A.a(q,s)
m=q[s]
s=j+3
if(!(s<b5))return A.a(q,s)
n=q[s]
s=j+4
if(!(s<b5))return A.a(q,s)
o=q[s]
s=j+5
if(!(s<b5))return A.a(q,s)
p=q[s]}b5=b1.c
if(!(b6<b5.length))return A.a(b5,b6)
i=b5[b6]
h=i>>>3
if((i&1)!==0){b5=b1.d
s=h+4
g=h+5
f=b4+1
e=b4+2
d=b4+3
c=b4+4
b=b4+5
a=q.$flags|0
a0=b5.length
if((i&4)!==0){if(!(s<a0))return A.a(b5,s)
a1=b5[s]
if(!(g<a0))return A.a(b5,g)
a2=b5[g]
a&2&&A.d(q)
b5=q.length
if(!(b4>=0&&b4<b5))return A.a(q,b4)
q[b4]=k
if(!(f>=0&&f<b5))return A.a(q,f)
q[f]=l
if(!(e>=0&&e<b5))return A.a(q,e)
q[e]=m
if(!(d>=0&&d<b5))return A.a(q,d)
q[d]=n
if(!(c>=0&&c<b5))return A.a(q,c)
q[c]=o+k*a1+m*a2
if(!(b>=0&&b<b5))return A.a(q,b)
q[b]=p+l*a1+n*a2}else{if(!(h<a0))return A.a(b5,h)
a3=b5[h]
a4=h+1
if(!(a4<a0))return A.a(b5,a4)
a5=b5[a4]
a4=h+2
if(!(a4<a0))return A.a(b5,a4)
a6=b5[a4]
a4=h+3
if(!(a4<a0))return A.a(b5,a4)
a7=b5[a4]
if(!(s<a0))return A.a(b5,s)
a8=b5[s]
if(!(g<a0))return A.a(b5,g)
a9=b5[g]
a&2&&A.d(q)
a=q.length
if(!(b4>=0&&b4<a))return A.a(q,b4)
q[b4]=k*a3+m*a5
if(!(f>=0&&f<a))return A.a(q,f)
q[f]=l*a3+n*a5
if(!(e>=0&&e<a))return A.a(q,e)
q[e]=k*a6+m*a7
if(!(d>=0&&d<a))return A.a(q,d)
q[d]=l*a6+n*a7
if(!(c>=0&&c<a))return A.a(q,c)
q[c]=k*a8+m*a9+o
if(!(b>=0&&b<a))return A.a(q,b)
q[b]=l*a8+n*a9+p}}else{if(h===0)b0=b7
else{b5=b1.f
s=h*2
g=b5.length
if(!(s<g))return A.a(b5,s)
f=b5[s];++s
if(!(s<g))return A.a(b5,s)
b0=b7*f+b5[s]}b5=b1.e
if(!(b6<b5.length))return A.a(b5,b6)
b5=b5[b6]
b5.toString
A.bx(b5,b0,k,l,m,n,o,p,q,b4)}b2.$flags&2&&A.d(b2)
b2[b6]=b3
return b4}return b1.jt(b6,b7,b8,b9,c0,c1,c2,c3,b2,c4.a,b3,!1)},
jt(c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=this,c7=d6.length
if(!(c8>=0&&c8<c7))return A.a(d6,c8)
if(d6[c8]===d8)return c8*6
for(s=d6.$flags|0,r=c6.b,q=r.length,p=c8,o=-1;;o=p,p=n){if(!(p>=0&&p<q))return A.a(r,p)
n=r[p]
if(n>=0){if(!(n>=0&&n<c7))return A.a(d6,n)
m=d6[n]===d8}else m=!0
if(m)break
s&2&&A.d(d6)
if(!(p<c7))return A.a(d6,p)
d6[p]=~o>>>0}for(m=c6.e,l=m.length,k=c6.f,j=k.length,i=c6.c,h=i.length,g=c6.d,f=g.length,e=d7.length,d=d7.$flags|0;;p=o,o=c5){c=p*6
if(!(p>=0&&p<q))return A.a(r,p)
b=r[p]
if(b<0){a=d5
a0=d4
a1=d3
a2=d2
a3=d1
a4=d0}else{a5=b*6
if(!(a5>=0&&a5<e))return A.a(d7,a5)
a4=d7[a5]
a6=a5+1
if(!(a6<e))return A.a(d7,a6)
a3=d7[a6]
a6=a5+2
if(!(a6<e))return A.a(d7,a6)
a2=d7[a6]
a6=a5+3
if(!(a6<e))return A.a(d7,a6)
a1=d7[a6]
a6=a5+4
if(!(a6<e))return A.a(d7,a6)
a0=d7[a6]
a6=a5+5
if(!(a6<e))return A.a(d7,a6)
a=d7[a6]}if(!(p<h))return A.a(i,p)
a7=i[p]
a8=a7>>>3
if((a7&1)!==0){a6=a8+4
a9=a8+5
b0=c+1
b1=c+2
b2=c+3
b3=c+4
b4=c+5
if((a7&4)!==0){if(!(a6<f))return A.a(g,a6)
b5=g[a6]
if(!(a9<f))return A.a(g,a9)
b6=g[a9]
d&2&&A.d(d7)
if(!(c>=0&&c<e))return A.a(d7,c)
d7[c]=a4
if(!(b0>=0&&b0<e))return A.a(d7,b0)
d7[b0]=a3
if(!(b1>=0&&b1<e))return A.a(d7,b1)
d7[b1]=a2
if(!(b2>=0&&b2<e))return A.a(d7,b2)
d7[b2]=a1
if(!(b3>=0&&b3<e))return A.a(d7,b3)
d7[b3]=a0+a4*b5+a2*b6
if(!(b4>=0&&b4<e))return A.a(d7,b4)
d7[b4]=a+a3*b5+a1*b6}else{if(!(a8<f))return A.a(g,a8)
b7=g[a8]
b8=a8+1
if(!(b8<f))return A.a(g,b8)
b9=g[b8]
b8=a8+2
if(!(b8<f))return A.a(g,b8)
c0=g[b8]
b8=a8+3
if(!(b8<f))return A.a(g,b8)
c1=g[b8]
if(!(a6<f))return A.a(g,a6)
c2=g[a6]
if(!(a9<f))return A.a(g,a9)
c3=g[a9]
d&2&&A.d(d7)
if(!(c>=0&&c<e))return A.a(d7,c)
d7[c]=a4*b7+a2*b9
if(!(b0>=0&&b0<e))return A.a(d7,b0)
d7[b0]=a3*b7+a1*b9
if(!(b1>=0&&b1<e))return A.a(d7,b1)
d7[b1]=a4*c0+a2*c1
if(!(b2>=0&&b2<e))return A.a(d7,b2)
d7[b2]=a3*c0+a1*c1
if(!(b3>=0&&b3<e))return A.a(d7,b3)
d7[b3]=a4*c2+a2*c3+a0
if(!(b4>=0&&b4<e))return A.a(d7,b4)
d7[b4]=a3*c2+a1*c3+a}}else{if(a8===0)c4=c9
else{a6=a8*2
if(!(a6<j))return A.a(k,a6)
a9=k[a6];++a6
if(!(a6<j))return A.a(k,a6)
c4=c9*a9+k[a6]}if(!(p<l))return A.a(m,p)
a6=m[p]
a6.toString
A.bx(a6,c4,a4,a3,a2,a1,a0,a,d7,c)}s&2&&A.d(d6)
if(!(p<c7))return A.a(d6,p)
d6[p]=d8
if(p===c8)return c
if(!(o>=0&&o<c7))return A.a(d6,o)
c5=~d6[o]>>>0}}}
A.jb.prototype={
$2(a,b){var s,r,q,p,o,n,m
if(Math.abs(a-1)<1e-12&&Math.abs(b)<1e-12)return 0
s=this.a
r=s.r
q=r>>>1
if(q>=65535)return-1
p=s.f
o=p.length
if(r+2>o){n=new Float64Array(o*2)
B.h.v(n,0,r,p)
s.f=n
r=n}else r=p
p=s.r
m=s.r=p+1
r.$flags&2&&A.d(r)
o=r.length
if(!(p<o))return A.a(r,p)
r[p]=a
s.r=m+1
if(!(m<o))return A.a(r,m)
r[m]=b
return q},
$S:41}
A.jd.prototype={
$3(a,b,c){var s,r,q,p=this.a,o=p.c++,n=p.a
if(o===n.length){s=o*2
r=new Int32Array(s)
B.f.v(r,0,o,n)
p.a=r
q=new Uint32Array(s)
B.k.v(q,0,o,p.b)
p.b=q}n=p.a
n.$flags&2&&A.d(n)
if(!(o<n.length))return A.a(n,o)
n[o]=a
p=p.b
p.$flags&2&&A.d(p)
if(!(o<p.length))return A.a(p,o)
p[o]=b
B.a.k(this.b,c)
return o},
$S:42}
A.jc.prototype={
$8(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m,l=Math.abs(c-1)<1e-12
if(l&&Math.abs(d)<1e-12&&Math.abs(e)<1e-12&&Math.abs(f-1)<1e-12&&Math.abs(g)<1e-12&&Math.abs(h)<1e-12)return a
s=l&&Math.abs(d)<1e-12&&Math.abs(e)<1e-12&&Math.abs(f-1)<1e-12
r=b?3:1
if(s)r|=4
l=this.a
q=l.e
p=q+6
l.e=p
o=l.d
if(p>o.length){n=Math.max(48,q*2)
m=new Float64Array(n)
B.h.v(m,0,q,o)
l.d=m
l=m}else l=o
l.$flags&2&&A.d(l)
o=l.length
if(!(q<o))return A.a(l,q)
l[q]=c
n=q+1
if(!(n<o))return A.a(l,n)
l[n]=d
n=q+2
if(!(n<o))return A.a(l,n)
l[n]=e
n=q+3
if(!(n<o))return A.a(l,n)
l[n]=f
n=q+4
if(!(n<o))return A.a(l,n)
l[n]=g
n=q+5
if(!(n<o))return A.a(l,n)
l[n]=h
return this.b.$3(a,(q<<3|r)>>>0,null)},
$S:43}
A.ja.prototype={
$3(a,b,c){return this.a.$3(a,c<<3>>>0,b)},
$S:44}
A.jk.prototype={
$2(a,b){A.bx(a,0,1,0,0,1,0,0,b,0)},
$S:45}
A.jj.prototype={
$5(a,b,c,d,e){var s,r,q=this.a,p=q.w++,o=p*4,n=q.x
if(o===n.length){s=Math.max(32,o*2)
r=new Int32Array(s)
B.f.v(r,0,o,n)
q.x=r
q=r}else q=n
q.$flags&2&&A.d(q)
n=q.length
if(!(o>=0&&o<n))return A.a(q,o)
q[o]=b
s=o+1
if(!(s<n))return A.a(q,s)
q[s]=c
s=o+2
if(!(s<n))return A.a(q,s)
q[s]=d
s=o+3
if(!(s<n))return A.a(q,s)
q[s]=(e<<3|a)>>>0
return p},
$S:46}
A.jl.prototype={
$2(a,b){var s=this.a.x,r=a*4+1
s.$flags&2&&A.d(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=b},
$S:7}
A.je.prototype={
$8(d1,d2,d3,d4,d5,d6,d7,d8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9=this,d0={}
d0.a=null
s=A.i([],t.k)
if(d2!==-1){r=c9.a.b
if(!(d2>=0&&d2<r.length))return A.a(r,d2)
q=(r[d2]&2)!==0}else q=!0
r=c9.a
p=c9.b
o=new A.ji(r,p)
n=c9.c
m=c9.d
l=c9.e
k=new A.jh(d0,r,d2,s,q,m,p,new A.jf(n,m,o,l,d4))
p=c9.r
j=c9.x
i=new A.jg(r,c9.f,p,m,n,o,l,d4,c9.w,j)
h=d1.x
for(g=h.length-1,n=c9.ax,m=c9.ay,l=c9.ch,f=d7<16,e=c9.as,d=c9.z,c=c9.Q,b=d7+1,a=d7<<1,a0=c9.at,a1=c9.y;g>=0;--g){if(!(g<h.length))return A.a(h,g)
a2=h[g]
a3=!0
if(!a2.e)if(!a2.ch)a3=a2.b==null&&a2.f==null
if(a3)continue
a4=a2.ay==null&&!a2.ge6()&&a2.Q===0&&a2.as==null&&a2.at==null
if(a4&&a2.f==null&&a2.b!=null){a3=a2.a
a5=a3.e
a6=255
if((a3.y&32)===0){a7=a5.a==null
if(!a7){a3=a5.q(0)
if(0>=a3.length)return A.a(a3,0)
a6=B.b.L(B.d.I(A.aV(a3[0])*255/100),0,255)
if(a6===0)continue}}else a7=!1
a3=r.Q++
a8=r.y
if(a3===a8.length){a9=Math.max(8,a3*2)
b0=new Float64Array(a9)
B.h.v(b0,0,a3,a8)
r.y=b0
b1=new Float64Array(a9)
B.h.v(b1,0,a3,r.z)
r.z=b1}a8=r.y
a8.$flags&2&&A.d(a8)
if(!(a3>=0&&a3<a8.length))return A.a(a8,a3)
a8[a3]=a2.c
a8=r.z
a8.$flags&2&&A.d(a8)
if(!(a3<a8.length))return A.a(a8,a3)
a8[a3]=a2.d
B.a.k(a1,a7?a5:null)
b2=p.$5(0,a3,0,a6,a7?1:0)
b3=k.$1(a2)
b4=r.w
a3=a2.b
a3.toString
i.$12(a3,b3,!1,1,0,0,1,0,0,1,0,d3&&(a2.gaS()&2)===0)
a3=r.w
if(a3===b4){r.w=a3-1;--r.Q
if(0>=a1.length)return A.a(a1,-1)
a1.pop()
continue}j.$2(b2,a3)
if(d8){B.a.k(d,a2)
B.a.k(c,r.w)}continue}b5=a2.f
if(a4&&b5!=null&&a2.b==null&&f&&a2.x==null&&a2.w!==0&&!b5.ge8()&&(a2.gaS()&4)===0){b6=1/a2.w
b7=d5*b6
a3=a2.r
b8=(d6-a3)*b6
b9=e.$2(b7,b8)
if(b9>=0){a8=a2.a
a5=a8.e
a6=255
if((a8.y&32)===0){a7=a5.a==null
if(!a7){a8=a5.q(0)
if(0>=a8.length)return A.a(a8,0)
a6=B.b.L(B.d.I(A.aV(a8[0])*255/100),0,255)
if(a6===0)continue}}else a7=!1
b3=k.$1(a2)
c0=a0.length
a8=r.at
c1=r.as
if(a8+6>c1.length){c2=Math.max(24,a8*2)
c3=new Float64Array(c2)
B.h.v(c3,0,a8,c1)
r.as=c3
a8=c3}else a8=c1
c1=r.at
c4=r.at=c1+1
a8.$flags&2&&A.d(a8)
c2=a8.length
if(!(c1>=0&&c1<c2))return A.a(a8,c1)
a8[c1]=a2.c
c5=r.at=c4+1
if(!(c4>=0&&c4<c2))return A.a(a8,c4)
a8[c4]=a2.d
c4=r.at=c5+1
if(!(c5>=0&&c5<c2))return A.a(a8,c5)
a8[c5]=a3
c5=r.at=c4+1
if(!(c4>=0&&c4<c2))return A.a(a8,c4)
a8[c4]=b6
c4=r.at=c5+1
a3=b5.c
a3===$&&A.J()
if(!(c5>=0&&c5<c2))return A.a(a8,c5)
a8[c5]=a3
r.at=c4+1
a3=b5.d
a3===$&&A.J()
if(!(c4>=0&&c4<c2))return A.a(a8,c4)
a8[c4]=a3
B.a.k(a0,a7?a5:null)
a3=a7?1:0
c6=p.$5(5,c0,0,b3,(a6<<8|a|a3)>>>0)
c7=r.w
c9.$8(b5,b3,d3&&(a2.gaS()&2)===0,b9,b7,b8,b,!1)
a3=r.w
if(a3===c7){r.w=a3-1
r.at-=6
if(0>=a0.length)return A.a(a0,-1)
a0.pop()
continue}p.$5(6,d7,0,0,0)
j.$2(c6,r.w)
if(d8){B.a.k(d,a2)
B.a.k(c,r.w)}continue}}c8=n.length
B.a.k(n,a2)
B.a.k(m,d1)
B.a.k(l,d2)
p.$5(4,c8,0,0,0)
if(d8){B.a.k(d,a2)
B.a.k(c,r.w)}}},
$S:47}
A.ji.prototype={
$7(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l,k,j=this
if(a<0)return j.b.$8(-1,!0,b,c,d,e,f,g)
s=j.a
r=s.b
if(!(a<r.length))return A.a(r,a)
r=r[a]
if((r&2)===0)return j.b.$8(a,!1,b,c,d,e,f,g)
q=r>>>3
s=s.d
r=s.length
if(!(q<r))return A.a(s,q)
p=s[q]
o=q+1
if(!(o<r))return A.a(s,o)
n=s[o]
o=q+2
if(!(o<r))return A.a(s,o)
m=s[o]
o=q+3
if(!(o<r))return A.a(s,o)
l=s[o]
o=q+4
if(!(o<r))return A.a(s,o)
o=s[o]
k=q+5
if(!(k<r))return A.a(s,k)
return j.b.$8(-1,!0,p*b+m*c,n*b+l*c,p*d+m*e,n*d+l*e,p*f+m*g+o,n*f+l*g+s[k])},
$S:48}
A.jf.prototype={
$2(a,b){var s=this,r=a.a,q=r.y
if((q&8)!==0)return b
if((q&1)!==0){q=s.b
s.a.$2(r,q)
return s.c.$7(b,q[0],q[1],q[2],q[3],q[4],q[5])}return s.d.$3(b,r,s.e)},
$S:49}
A.jh.prototype={
$1(a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=this
if((a2.gaS()&8)===0)return a1.c
if(a2.CW!==0){s=a1.a.a
r=s==null?null:s.h(0,a2)
if(r!=null)return r}s=a1.d
B.a.n(s)
q=a1.c
p=a1.e
o=a1.a
n=a2
for(;;){if(!(n!=null&&(n.gaS()&8)!==0))break
if((n.gaS()&2)===0&&p){m=s.length
for(l=n;l!=null;l=l.db){p=o.a
r=p==null?null:p.h(0,l)
if(r!=null&&r>=0){q=r
break}if((l.a.y&8)===0||l.CW>1||l.b!=null||l.f!=null)B.a.k(s,l)}if(q!==-1){p=a1.b
k=p.b
if(!(q>=0&&q<k.length))return A.a(k,q)
j=k[q]>>>3
p=p.d
k=p.length
if(!(j<k))return A.a(p,j)
i=p[j]
h=j+1
if(!(h<k))return A.a(p,h)
g=p[h]
h=j+2
if(!(h<k))return A.a(p,h)
f=p[h]
h=j+3
if(!(h<k))return A.a(p,h)
e=p[h]
h=j+4
if(!(h<k))return A.a(p,h)
d=p[h]
h=j+5
if(!(h<k))return A.a(p,h)
c=p[h]}else{i=1
g=0
f=0
e=1
d=0
c=0}for(b=s.length-1,p=a1.f,k=a1.r,h=t.f8;b>=m;--b){if(!(b<s.length))return A.a(s,b)
a=s[b]
A.bx(a.a,0,i,g,f,e,d,c,p,0)
i=p[0]
g=p[1]
f=p[2]
e=p[3]
d=p[4]
c=p[5]
if(b>m)a0=a.CW>1||a.b!=null||a.f!=null
else a0=!1
if(a0){a0=o.a
if(a0==null)a0=o.a=new A.Z(h)
a0.j(0,a,k.$8(-1,!0,i,g,f,e,d,c))}}B.a.sl(s,m)
q=k.$8(-1,!0,i,g,f,e,d,c)
if(n.CW!==0){p=o.a;(p==null?o.a=new A.Z(h):p).j(0,n,q)}break}B.a.k(s,n)
n=n.db
if(n!=null){k=o.a
r=k==null?null:k.h(0,n)
if(r!=null){q=r
break}}}for(b=s.length-1,p=a1.w,k=t.f8;b>=0;--b){if(!(b<s.length))return A.a(s,b)
a=s[b]
q=p.$2(a,q)
if(a.CW!==0){h=o.a;(h==null?o.a=new A.Z(k):h).j(0,a,q)}}return q},
$S:50}
A.jg.prototype={
$12(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=b0.c,a8=a7.y,a9=-1
if((a8&32)===0){s=a7.e
if(s.a!=null){s=s.q(0)
if(0>=s.length)return A.a(s,0)
r=A.aV(s[0])
if(r<=0)return
q=b9*(r/100)
p=c0}else{o=a6.b
n=o.length
B.a.k(o,s)
a9=a6.c.$5(1,n,0,c0,0)
p=c0+1
q=b9}}else{p=c0
q=b9}m=c1&&(a8&1)!==0
if((a8&8)===0)if((a8&1)!==0){a8=a6.d
if(b2){A.bx(a7,0,b3,b4,b5,b6,b7,b8,a8,0)
l=a8[0]
k=a8[1]
j=a8[2]
i=a8[3]
h=a8[4]
g=a8[5]
f=b2}else{a6.e.$2(a7,a8)
l=a8[0]
k=a8[1]
j=a8[2]
i=a8[3]
h=a8[4]
g=a8[5]
f=!0}e=b1}else{if(b2){e=a6.f.$7(b1,b3,b4,b5,b6,b7,b8)
f=!1
l=1
k=0
j=0
i=1
h=0
g=0}else{g=b8
h=b7
i=b6
j=b5
k=b4
l=b3
f=b2
e=b1}e=a6.r.$3(e,a7,a6.w)}else{g=b8
h=b7
i=b6
j=b5
k=b4
l=b3
f=b2
e=b1}d=f?-2:e
for(c=b0.gcC()-1,a8=b0.b,s=t.p,o=t.j.b(a8),b=t.R,a=a6.c,a0=a6.x,a1=q*255,a2=a6.f;c>=0;--c){if(o){b.a(a8)
if(!(c<a8.length))return A.a(a8,c)
a3=a8[c]}else{s.a(a8)
a3=a8}if(a3 instanceof A.M)a6.$12(a3,e,f,l,k,j,i,h,g,q,p,m)
else if(a3 instanceof A.al){a4=B.b.L(B.d.V(a1),0,255)
if(a4===0)continue
a5=a0.length
B.a.k(a0,a3)
if(d===-2)d=a2.$7(e,l,k,j,i,h,g)
a.$5(3,a5,d,a4,m?1:0)}}if(a9!==-1){a.$5(2,c0,0,0,0)
a6.y.$2(a9,a6.a.w)}},
$S:51}
A.j7.prototype={
$1(a){var s,r,q,p,o=this.a
if(a<=B.h.gZ(o))return 0
if(a>=B.h.ga3(o))return this.b
s=this.b
for(r=o.length,q=0;q<s;){p=q+s>>>1
if(!(p<r))return A.a(o,p)
if(o[p]<a)q=p+1
else s=p}return q},
$S:52}
A.j8.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=new A.j9(a,f.a,f.b)
for(s=f.c,r=f.e,q=f.d,p=0,o=0,n=0;m=s.length,n<=m;++n,o=k,p=l){l=0
k=0
if(n<m){j=s[n]
i=q.$1(j.c)
h=q.$1(j.d)
if(!(i>=h)){k=h
l=i}}if(n===0)g=0
else{m=n-1
if(!(m>=0&&m<r.length))return A.a(r,m)
g=r[m]}if(o<=l||k<=p){e.$3(p,o,g)
e.$3(l,k,g)}else{e.$3(Math.min(p,l),Math.max(p,l),g)
e.$3(Math.min(o,k),Math.max(o,k),g)}}},
$S:53}
A.j9.prototype={
$3(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(a>=b)return
s=k.a
if(s==null){s=k.b
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
s.$flags&2&&A.d(s)
s[a]=q+1
if(!(b>=0&&b<r))return A.a(s,b)
s[b]=s[b]-1}else{r=k.c
q=r.length
if(!(a>=0&&a<q))return A.a(r,a)
p=r[a]
o=k.b
n=o.length
m=o.$flags|0
while(p<b){if(!(p>=0&&p<n))return A.a(o,p)
l=o[p]
m&2&&A.d(o)
o[p]=l+1
s.$flags&2&&A.d(s)
if(!(l>=0&&l<s.length))return A.a(s,l)
s[l]=c
l=p+1
if(!(l<q))return A.a(r,l)
p=r[l]}}},
$S:20}
A.cS.prototype={
an(a,b,c){A.o7(c,t.K,"T","_remember")
c.a(a)
c.a(b)
this.e.j(0,a,b)
return b},
J(a){var s,r,q=t.A
q.a(a)
s=a.a
if(s!=null)return a
r=t.mc.a(this.e.h(0,a))
return r==null?this.an(a,new A.F(s,a.b,a.c),q):r},
bI(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null,d=f.c
if(d!=null){s=d.h(0,new A.C(b,B.C))
r=d.h(0,new A.C(b,B.y))
q=d.h(0,new A.C(b,B.O))
p=d.h(0,new A.C(b,B.t))
o=s==null
if(!o||r!=null||q!=null||p!=null){n=f.J(a.a)
m=f.J(o?a.b:s)
l=f.J(r==null?a.c:r)
k=f.J(q==null?a.d:q)
j=f.J(p==null?a.e:p)
if(!o||a.f==null)i=e
else{i=a.f
i.toString
i=f.J(i)}if(!o||a.r==null)o=e
else{o=a.r
o.toString
o=f.J(o)}h=a.w
h=h==null?e:f.J(h)
g=a.x
return A.hj(n,m,l,k,j,i,o,h,g==null?e:f.J(g))}}if((a.y&40)===40)return $.bA()
o=t.iw.a(f.e.h(0,a))
if(o==null){o=f.J(a.a)
n=f.J(a.b)
m=f.J(a.c)
l=f.J(a.d)
k=f.J(a.e)
j=a.f
j=j==null?e:f.J(j)
i=a.r
i=i==null?e:f.J(i)
h=a.w
h=h==null?e:f.J(h)
g=a.x
o=f.an(a,A.hj(o,n,m,l,k,j,i,h,g==null?e:f.J(g)),t.cl)}return o},
bL(a){var s,r,q,p,o,n,m,l,k=this,j=t.n
j.a(a)
s=k.e
r=s.h(0,a)
if(r!=null)return j.a(r)
if(a instanceof A.M)return k.f7(a)
if(a instanceof A.L)return k.an(a,new A.L(k.bL(a.a)),j)
if(a instanceof A.bf){q=a.a
s=t.gH.a(s.h(0,q))
if(s==null){s=q.a
p=A.a7(s)
o=p.i("au<1,I>")
s=A.ah(new A.au(s,p.i("I(1)").a(k.gey()),o),o.i("an.E"))
s=k.an(q,A.nv(s,k.J(q.b),k.J(q.c),k.J(q.d),q.e),t.a9)}return k.an(a,new A.bf(s,a.b),j)}if(a instanceof A.aZ){s=a.a
q=A.a7(s)
p=q.i("au<1,I>")
s=A.ah(new A.au(s,q.i("I(1)").a(k.gey()),p),p.i("an.E"))
s.$flags=1
return k.an(a,A.nn(s,a.b),j)}if(a instanceof A.bY)return k.an(a,new A.bY(t.eq.a(k.bL(a.b)),k.J(a.c)),j)
if(a instanceof A.ao)return k.an(a,new A.ao(k.J(a.c),a.d,a.e,a.f),j)
if(a instanceof A.aK)return k.an(a,new A.aK(a.b,a.c,k.J(a.d),k.J(a.e),k.J(a.f)),j)
if(a instanceof A.bd){s=k.J(a.d)
q=k.J(a.e)
p=k.J(a.f)
o=k.J(a.r)
n=k.J(a.w)
m=a.x
m=m==null?null:k.J(m)
l=a.y
l=l==null?null:k.J(l)
return k.an(a,new A.bd(a.b,a.c,s,q,p,o,n,m,l),j)}throw A.b(A.as("Unknown compiled geometry"))},
ht(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.e,d=e.h(0,a)
if(d!=null)return t.p.a(d)
if(a instanceof A.M)return g.f7(a)
if(a instanceof A.al){s=g.dD(a.a)
r=g.c
q=r==null
p=q?f:r.h(0,new A.C(a,B.p))
if(p==null){p=a.e
p=p==null?f:p.kW(g.b,a.b)}p=g.J(p==null?a.b:p)
o=q?f:r.h(0,new A.C(a,B.t))
o=g.J(o==null?a.c:o)
n=q?f:r.h(0,new A.C(a,B.F))
n=g.J(n==null?a.d:n)
m=a.w
if(m==null)r=f
else{l=t.ku.a(e.h(0,m))
if(l==null){l=m.a
r=q?f:r.h(0,new A.C(a,B.z))
r=g.J(r==null?m.c:r)
q=g.J(m.d)
k=g.J(m.e)
j=m.w
i=m.f
i=i==null?f:g.J(i)
h=m.r
r=g.an(m,A.lN(l,r,q,k,j,i,h==null?f:g.J(h)),t.iB)}else r=l}q=a.x
if(q==null)e=f
else{e=t.dU.a(e.h(0,q))
if(e==null){e=q.a
m=A.a7(e)
l=m.i("au<1,F>")
e=A.ah(new A.au(e,m.i("F(1)").a(g.gl1()),l),l.i("an.E"))
e=g.an(q,A.lL(e,g.J(q.b)),t.oh)}}return g.an(a,new A.al(s,p,o,n,a.e,a.f&63,a.r,r,e),t.p)}throw A.b(A.as("Unknown compiled paint"))},
dD(a){var s,r,q,p,o=t.n
if(o.b(a))return this.bL(a)
t.u.a(a)
s=J.A(a)
if(s.gT(a))return B.M
r=s.gl(a)
q=J.mJ(r,o)
for(p=0;p<r;++p)q[p]=this.bL(s.h(a,p))
return q},
eW(a){var s,r,q,p=t.p
if(p.b(a))return this.ht(a)
t.R.a(a)
s=a.length
if(s===0)return B.J
r=J.mJ(s,p)
for(q=0;q<s;++q)r[q]=this.ht(a[q])
return r},
f7(a){var s=this
return s.an(a,new A.M(s.dD(a.a),s.eW(a.b),s.bI(a.c,a)),t.ct)},
kI(a){var s,r,q,p,o=this,n=t.J
n.a(a)
s=t.ib.a(o.e.h(0,a))
if(s==null){s=a.a
r=o.J(s.c)
q=o.J(a.c)
p=a.e
p=p==null?null:o.J(p)
n=o.an(a,A.qh(new A.ao(r,s.d,s.e,s.f),a.b,q,a.d,p),n)}else n=s
return n},
bK(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=null,a1=a.e,a2=a1.h(0,a3)
if(a2!=null)return t.c.a(a2)
s=a.a
r=A.eJ(s==null?a3.b:s,B.u)
s=a3.c
s===$&&A.J()
r.c=s
s=a3.d
s===$&&A.J()
r.d=s
s=a3.e
s===$&&A.J()
r.e=s
s=a3.f
s===$&&A.J()
r.f=s
s=a3.r
s===$&&A.J()
r.r=s
r.y=a3.y
r.z=a3.z
r.Q=a3.Q
r.ax=a3.ax
for(s=a3.x,q=s.length,p=a.gkH(),o=t.ji,n=r.x,m=t.ct,l=t.K,k=0;k<s.length;s.length===q||(0,A.a9)(s),++k){j=s[k]
i=a.bI(j.a,j)
h=j.b
if(h==null)h=a0
else{g=o.a(a1.h(0,h))
if(g==null){g=new A.M(a.dD(h.a),a.eW(h.b),a.bI(h.c,h))
A.o7(m,l,"T","_remember")
a1.j(0,h,g)
h=g}else h=g}g=j.f
g=g==null?a0:a.bK(g)
f=j.x
f=f==null?a0:a.J(f)
e=j.z
if(e==null)e=a0
else{d=A.a7(e)
c=d.i("au<1,ax>")
e=A.ah(new A.au(e,d.i("ax(1)").a(p),c),c.i("an.E"))}d=j.at
d=d==null?a0:new A.h5(a.J(d.a),a.J(j.at.b))
c=j.as
c=c==null?a0:new A.h7(c.a,c.b,c.c)
b=new A.ap(i,h,j.c,j.d,j.e,g,j.r,j.w,f,j.y,e,j.Q,c,d,j.ax)
b.cx=j.cx
b.CW=j.CW
b.ch=j.ch
a1.j(0,j,b)
B.a.k(n,b)}A.rm(a3,r)
return a.an(a3,r,t.c)}}
A.jm.prototype={
kv(){var s,r,q,p,o
for(s=this.b,r=s.length,q=s.$flags|0,p=0,o=1;o<r;++o){if(s[o]!==0)p=o
q&2&&A.d(s)
s[o]=p}return s},
bc(a,b){var s,r,q,p=this,o=p.c
if(a<o)a=o
if(a>=b)return
s=p.b
if(a+1===b){s.$flags&2&&A.d(s)
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a]=1}else B.S.aw(s,a,b,1)
if(a===p.c){r=s.length
for(;;){if(b<r){if(!(b>=0))return A.a(s,b)
q=s[b]!==0}else q=!1
if(!q)break;++b}p.c=b}},
hp(a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this
if(a4.c>=a9)return
s=new A.jR(a4,a6,a7)
for(r=a5.x,q=r.length,p=a7>0,o=a4.a,n=o<0,m=Math.abs(a6)<4294967296,l=Math.abs(o)<4294967296,k=0;k<r.length;r.length===q||(0,A.a9)(r),++k){j=r[k]
if(a4.c>=a9)return
if(j.CW!==0)s.ek(j.a,a8,a9,!0)
if(!j.e)i=j.b==null&&j.f==null
else i=!0
if(i)continue
h=s.cB(p?j.c:j.d)
g=s.cB(p?j.d:j.c)
f=Math.max(a8,h)
e=Math.min(a9,g)
if(f>=e)continue
if(f>a8)a4.bc(f,f+1)
if(e<a9)a4.bc(e,e+1)
if(a4.c>=e)continue
i=j.a
if(j.CW!==0)s.O(i.e,f,e)
else s.hM(i,f,e)
if(a4.c>=e)continue
d=j.z
if(d!=null)for(i=d.length,c=0;c<d.length;d.length===i||(0,A.a9)(d),++c){b=d[c]
if(b.b==="n")continue
s.bb(b.a,f,e)
s.O(b.c,f,e)
s.O(b.e,f,e)}a=j.at
if(a!=null){s.O(a.a,f,e)
s.O(a.b,f,e)}a0=j.b
if(a0!=null){s.sjW(null)
s.er(a0,f,e)}a1=j.f
if(a1==null||a4.c>=e)continue
i=j.x
if(i!=null)s.O(i,f,e)
else{i=j.w
a2=!1
if(Math.abs(i)===1){a3=j.r
if(Math.abs(a3)<4294967296)a3=a3===(a3<0?Math.ceil(a3):Math.floor(a3))
else a3=!1
if(a3){if(l)a2=o===(n?Math.ceil(o):Math.floor(o))
else a2=!1
a2=a2&&m}}if(a2)a4.hp(a1,a6+a7*B.d.I(j.r),a7*B.d.I(i),f,e)
else a4.bc(f,e)}}}}
A.jR.prototype={
cB(a){var s,r,q,p=this,o=p.a,n=o.a,m=o.b.length
o=p.c>0
s=p.b
r=B.d.L(o?a+s-n:s-a-n,-1,m)
q=o?Math.max(0,B.d.bz(r)):Math.min(m,B.d.b0(r)+1)
for(;;){if(!(q>0&&p.fC(q-1,a)))break;--q}for(;;){if(!(q<m&&!p.fC(q,a)))break;++q}return q},
fC(a,b){var s=this.b,r=this.a.a
return this.c>0?r+a-s>=b:s-(r+a)<b},
O(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=a==null?null:a.b
if(g==null||h.a.c>=c)return
s=g.a
r=s.a
q=g.e
if(!(q>=0&&q<r.length))return A.a(r,q)
p=h.cB(r[q])
for(r=g.b-1,o=h.a,n=g.w,m=0;m<r;m=l,p=i){l=m+1
k=s.a
j=q+l
if(!(j<k.length))return A.a(k,j)
i=h.cB(k[j])
k=s.c
j=n+m
if(!(j>=0&&j<k.length))return A.a(k,j)
if((k[j]&1)!==0){if(i>=b&&i<c)o.bc(i,i+1)}else o.bc(Math.max(b,Math.min(p,i)),Math.min(c,Math.max(p,i)+1))
if(o.c>=c)return}},
ek(a,b,c,d){var s=this,r=a.y
if((r&16)!==0)return
if(!d)s.O(a.e,b,c)
if((r&1)!==0)return
s.O(a.b,b,c)
s.O(a.f,b,c)
s.O(a.r,b,c)
s.O(a.c,b,c)
s.O(a.d,b,c)
s.O(a.a,b,c)
s.O(a.w,b,c)
s.O(a.x,b,c)},
hM(a,b,c){return this.ek(a,b,c,!1)},
er(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.a
if(c.c>=a0||a.gN())return
d.hM(a.c,b,a0)
s=a.b
r=t.p
q=t.j
p=q.b(s)
o=t.R
n=t.n
m=t.u
l=0
for(;;){if(!(l<(p?s.length:1)))break
A:{if(c.c>=a0)return
if(p){o.a(s)
if(!(l<s.length))return A.a(s,l)
k=s[l]}else{r.a(s)
k=s}if(k instanceof A.M)d.er(k,b,a0)
else if(k.gN())break A
else if(k instanceof A.al){d.O(k.b,b,a0)
d.O(k.c,b,a0)
d.O(k.d,b,a0)
j=k.w
if(j!=null){d.O(j.c,b,a0)
d.O(j.d,b,a0)
d.O(j.e,b,a0)
d.O(j.f,b,a0)
d.O(j.r,b,a0)}i=k.x
if(i!=null){d.O(i.b,b,a0)
for(h=i.a,g=h.length,f=0;f<h.length;h.length===g||(0,A.a9)(h),++f)d.O(h[f],b,a0)}e=0
for(;;){h=k.a
if(!(e<(q.b(h)?J.aa(h):1)))break
h=k.a
d.bb(q.b(h)?J.O(m.a(h),e):n.a(h),b,a0);++e}}else c.bc(b,a0)}++l}},
bb(a,b,c){var s,r,q,p,o,n,m=this,l=m.a
if(l.c>=c||a.gao())return
A:{if(a instanceof A.L){m.bb(a.a,b,c)
break A}if(a instanceof A.M){m.ek(a.c,b,c,!0)
l=t.n
s=t.j
r=t.u
q=0
for(;;){p=a.a
if(!(q<(s.b(p)?J.aa(p):1)))break
p=a.a
m.bb(s.b(p)?J.O(r.a(p),q):l.a(p),b,c);++q}break A}if(a instanceof A.aZ){for(l=B.a.gG(a.a);l.u();)m.bb(l.gB(),b,c)
break A}if(a instanceof A.bf){o=a.a
l=m.d
if(!(l==null?m.d=new A.aU(t.lH):l).k(0,o))return
m.O(o.b,b,c)
m.O(o.c,b,c)
m.O(o.d,b,c)
for(l=o.a,s=l.length,n=0;n<l.length;l.length===s||(0,A.a9)(l),++n)m.bb(l[n],b,c)
break A}if(a instanceof A.bY){m.O(a.c,b,c)
m.bb(a.b,b,c)
break A}if(a instanceof A.ao){m.O(a.c,b,c)
break A}if(a instanceof A.aK){m.O(a.d,b,c)
m.O(a.e,b,c)
m.O(a.f,b,c)
break A}if(a instanceof A.bd){m.O(a.d,b,c)
m.O(a.e,b,c)
m.O(a.f,b,c)
m.O(a.r,b,c)
m.O(a.w,b,c)
m.O(a.x,b,c)
m.O(a.y,b,c)
break A}l.bc(b,c)}},
sjW(a){this.d=t.et.a(a)}}
A.cj.prototype={
ge7(){var s,r=!1
if(this.w){s=this.f
if(s!=null)if(s.a!=null){r=s.q(0)
if(0>=r.length)return A.a(r,0)
r=r[0]!==0}else r=!0}return r},
kx(a,b,c){var s,r,q,p,o=this.f
if(o==null)o=null
else{o=o.q(a)
if(0>=o.length)return A.a(o,0)
o=o[0]}s=(o==null?0:o)*0.01
if(s===0)return null
if(s<=-1)r=-0.99
else r=s>=1?0.99:s
o=Math.atan2(c,b)
q=this.r
if(q==null)q=null
else{q=q.q(a)
if(0>=q.length)return A.a(q,0)
q=q[0]}p=o+(q==null?0:q)*3.141592653589793/180
return new A.C(Math.cos(p)*r,Math.sin(p)*r)}}
A.L.prototype={
gN(){return this.a.gN()},
gao(){return this.a.gao()},
aB(a){return this.a.aB(a)},
$iI:1}
A.bf.prototype={
gN(){return this.a.gN()},
gao(){return this.a.gN()},
aB(a){var s=this.a.a,r=this.b
if(!(r<s.length))return A.a(s,r)
return s[r].aB(a)},
$iI:1}
A.c_.prototype={
gN(){var s,r=this,q=r.f
if(q===$){s=r.b.a!=null&&r.c.a!=null&&r.d.a!=null&&B.a.b9(r.a,new A.jZ())
r.f!==$&&A.b0()
q=r.f=s}return q}}
A.jZ.prototype={
$1(a){return t.n.a(a).gao()},
$S:2}
A.eK.prototype={
gN(){var s,r=this,q=r.e
if(q===$){s=r.b.a!=null&&B.a.b9(r.a,new A.j2())
r.e!==$&&A.b0()
q=r.e=s}return q}}
A.j2.prototype={
$1(a){return t.A.a(a).a!=null},
$S:58}
A.hc.prototype={
kc(a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this.e.h(0,a1),b=c.a,a=c.b,a0=c.c
for(s=t.N,r=this.b,q=this.d,p=t.z,o=a2.e,n=b;n<a;++n){if(!(n>=0&&n<r.length))return A.a(r,n)
m=r[n]
l=m.a
k=l.b
j=o.h(0,l.a)
if(j==null)continue
i=A.ah(q,p)
h=m.b.a
g=h[1]
f=A.a7(g)
e=new A.cM(g,a0,null,f.i("cM<1>"))
e.i8(g,a0,null,f.c)
B.a.av(i,e)
d=A.fD(i,!1,s)
d.$flags=3
i=h[3]
B.a.k(r,new A.C(new A.C(j,k),new A.dy([h[0],d,k,i])))}},
fF(a,b,c,d,e){var s,r
t.bF.a(c)
s=t.f.b(d)?d.h(0,"sid"):null
r=typeof s=="string"?s:null
B.a.k(this.b,new A.C(new A.C(a,b),new A.dy([e,c,b,r])))},
be(a,b,c,d){return this.fF(a,b,c,d,null)},
bI(a,b){var s=this,r=t.f.b(b)?b:B.aM,q=A.cG(s.d,t.N)
s.be(a,B.C,q,r.h(0,"p"))
s.be(a,B.O,q,r.h(0,"r"))
s.be(a,B.y,q,r.h(0,"s"))
s.be(a,B.t,q,r.h(0,"o"))},
hJ(a,b){var s,r,q,p,o,n,m=this
t.P.a(b)
s=A.ah(m.d,t.z)
if(!J.n(b.h(0,"ty"),1))s.push(typeof b.h(0,"nm")=="string"?A.E(b.h(0,"nm")):"")
r=A.cG(s,t.N)
if(a.w==null){s=a.e
if(s==null)q=a.b.a
else{s=s.b
q=s==null?null:s.a}s=b.h(0,"c")
if(q==null)p=null
else{p=q.length
if(0>=p)return A.a(q,0)
o=A.c3(q[0])
if(1>=p)return A.a(q,1)
n=A.c3(q[1])
if(2>=p)return A.a(q,2)
n=(o<<16|n<<8|A.c3(q[2]))>>>0
p=n}m.fF(a,B.p,r,s,p)}else m.be(a,B.z,r,J.O(b.h(0,"g"),"k"))
if(!J.n(b.h(0,"ty"),1))m.be(a,B.t,r,b.h(0,"o"))
if((a.f&1)!==0)m.be(a,B.F,r,b.h(0,"w"))},
js(a,b){var s,r,q,p,o,n,m,l,k,j=new A.C(a,b),i=this.c,h=i.h(0,j)
if(h!=null)return h
s=A.i([],t.kk)
for(r=this.b,q=r.length,p=a.a.a,o=a.c,n=a.b,m=0;m<r.length;r.length===q||(0,A.a9)(r),++m){l=r[m]
k=l.b.a
if(k[2]!==b)continue
switch(p){case 0:k=k[3]===B.a.gak(n)
break
case 1:k=A.qq(n,k[1])
break
case 2:k=k[0]==o
break
case 3:k=!0
break
default:k=null}if(k)B.a.k(s,l.a)}if(s.length>4096)return s
if(i.a>=32)i.H(0,new A.ag(i,A.m(i).i("ag<1>")).gZ(0))
i.j(0,j,s)
return s},
hf(a,b){var s,r,q=b==null?null:b.a
if(q==null)q=B.u
s=this.jj(a.b.b)
r=this.a
r===$&&A.J()
return new A.cS(a,q,s,new A.Z(t.g)).bK(r)},
jj(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=null
t.gN.a(a1)
s=A.B(t.j7,t.A)
for(r=a1.length,q=t.r,p=0;p<r;++p){o=a1[p]
n=o.b
for(m=this.js(o.a,n),l=m.length,k=o.d,j=o.c===B.N,i=n===B.z,h=n.a,g=a0,f=0;f<m.length;m.length===l||(0,A.a9)(m),++f){e=m[f]
if(i){d=q.a(e.a).w
d.toString
c=s.h(0,e)
if(c==null)c=d.c
s.j(0,e,A.r3(c,d.a,k))}else if(j){if(g==null){g=A.o0(o)
d=g}else d=g
s.j(0,e,d)}else{b=e.a
A:{if(b instanceof A.ap){d=b.a
break A}if(b instanceof A.M){d=b.c
break A}d=a0
break A}a=s.h(0,e)
if(a==null){switch(h){case 1:d=b instanceof A.al?b.c:d.e
break
case 4:d=d.f==null?d.b:A.k(A.a0("Relative translation needs a combined position track",a0))
break
case 3:d=d.d
break
case 5:d=d.c
break
default:d=A.k(A.a0("Unsupported relative property: "+n.C(0),a0))}a=d}s.j(0,e,A.nW(a,new A.jL(k,o)))}}}return s}}
A.jL.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k
for(s=this.a,r=s.length,q=a.$flags|0,p=a.length,o=this.b.c===B.a5,n=0;n<r;++n){m=s[n]
l=b+n
if(o){if(!(l>=0&&l<p))return A.a(a,l)
k=a[l]+m}else{if(!(l>=0&&l<p))return A.a(a,l)
k=a[l]*m}q&2&&A.d(a)
if(!(l>=0&&l<p))return A.a(a,l)
a[l]=k
if(!isFinite(a[l]))throw A.b(A.a0("Relative value exceeds float32 range",null))}},
$S:21}
A.kn.prototype={
$1(a){var s,r,q,p,o,n,m=this
if(m.a){s=m.b.d
if(!(a<s.length))return A.a(s,a)
s=A.j(s[a])
s=A.i([B.b.K(s,16)/255,(B.b.K(s,8)&255)/255,(s&255)/255],t.t)}else{s=m.d
r=t.t
q=m.b.d
if(m.c){p=a*2
o=q.length
if(!(p<o))return A.a(q,p)
n=q[p];++p
if(!(p<o))return A.a(q,p)
r=A.i([n*s,q[p]*s],r)
s=r}else{if(!(a<q.length))return A.a(q,a)
s=A.i([q[a]*s],r)}}return s},
$S:90}
A.kg.prototype={
$2(a,b){var s,r,q,p
for(s=this.a,r=this.b,q=0;q<s;++q){p=b+4*q+1
B.e.R(a,p,p+3,r,3*q)}},
$S:21}
A.bY.prototype={
gN(){return this.b.gN()&&this.c.a!=null},
bW(a){return this.b.bW(a)},
bX(a,b){this.b.bX(a,b)
return!0},
jV(b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this
if(b5.f!=null)s=b5.b.gN()&&b5.c.a!=null||b5.w===b6
else s=!1
if(s){s=b5.f
s.toString
return s}b5.w=b6
r=b5.b
s=r instanceof A.ao
if(s){q=r.c.q(b6)
b5.x=r.d
b5.y=r.f}else if(r instanceof A.aK){p=r.d.q(b6)
o=r.e.q(b6)
n=p.length
if(0>=n)return A.a(p,0)
m=p[0]
if(1>=n)return A.a(p,1)
l=p[1]
n=o.length
if(0>=n)return A.a(o,0)
k=o[0]/2
if(1>=n)return A.a(o,1)
j=o[1]/2
q=b5.d
if(q==null)q=b5.d=new Float32Array(24)
n=m+k
q.$flags&2&&A.d(q)
i=q.length
if(6>=i)return A.a(q,6)
q[6]=n
q[0]=n
n=m-k
if(18>=i)return A.a(q,18)
q[18]=n
q[12]=n
n=l-j
if(19>=i)return A.a(q,19)
q[19]=n
q[1]=n
n=l+j
q[13]=n
q[7]=n
b5.y=r.c}else q=b5.jC(t.cf.a(r),b6)
n=b5.c.q(b6)
if(0>=n.length)return A.a(n,0)
h=n[0]
if(h<=0||q.length<12){if(s&&r.c.a==null){b5.f=null
return q}return b5.f=q}g=b5.e
if(g==null||g.length<q.length*2){g=new Float32Array(q.length*2)
b5.e=g}for(s=q.length,n=s-6,f=0,e=0;e<s;e=c){d=e===0
c=e+6
b=c===s
if(!b5.x)i=d||b
else i=!1
a=!0
if(!i){i=e+2
if(!(i<s))return A.a(q,i)
if(q[i]===0){i=e+3
if(!(i<s))return A.a(q,i)
if(q[i]===0){i=e+4
if(!(i<s))return A.a(q,i)
if(q[i]===0){i=e+5
if(!(i<s))return A.a(q,i)
i=q[i]!==0}else i=a}else i=a}else i=a}else i=a
if(i){a0=f+6
B.e.R(g,f,a0,q,e)
f=a0
continue}m=q[e]
i=e+1
if(!(i<s))return A.a(q,i)
l=q[i]
for(i=e-6,a1=0;a1<2;++a1){a=a1===0
if(a)a2=d?n:i
else a2=b?0:c
if(!(a2>=0&&a2<s))return A.a(q,a2)
a3=q[a2]-m
a4=a2+1
if(!(a4<s))return A.a(q,a4)
a5=q[a4]-l
a6=Math.sqrt(a3*a3+a5*a5)
a7=a6===0?0:Math.min(0.5,h/a6)
a8=a3*a7
a9=a5*a7
g.$flags&2&&A.d(g)
a4=g.length
if(!(f>=0&&f<a4))return A.a(g,f)
g[f]=m+a8
b0=f+1
if(!(b0<a4))return A.a(g,b0)
g[b0]=l+a9
b0=f+2
b1=f+3
b2=f+4
b3=f+5
if(!(b3<a4))return A.a(g,b3)
g[b3]=0
if(!(b2<a4))return A.a(g,b2)
g[b2]=0
if(!(b1<a4))return A.a(g,b1)
g[b1]=0
if(!(b0<a4))return A.a(g,b0)
g[b0]=0
b4=f+(a?4:2)
if(!(b4<a4))return A.a(g,b4)
g[b4]=-a8*0.5519
b0=b4+1
if(!(b0<a4))return A.a(g,b0)
g[b0]=-a9*0.5519
f+=6}}return b5.f=f===g.length?g:A.mG(g,0,f)},
jC(a,b){var s,r,q,p,o={},n=a.d.q(b)
if(0>=n.length)return A.a(n,0)
s=B.d.L(n[0],1,1024)
r=a.b?B.d.bz(s)*2:B.d.b0(s)
q=this.d
if(q==null||q.length<(r+1)*6)q=this.d=new Float32Array((r+1)*6)
o.a=0
n=new A.jQ(o,q)
a.f5(b,n,n,new A.jO(o,q,n),new A.jP())
o=o.a-=6
n=o+2
p=q.length
if(!(n>=0&&n<p))return A.a(q,n)
n=q[n]
q.$flags&2&&A.d(q)
if(2>=p)return A.a(q,2)
q[2]=n
n=o+3
if(!(n>=0&&n<p))return A.a(q,n)
n=q[n]
if(3>=p)return A.a(q,3)
q[3]=n
return A.mG(q,0,o)},
kw(a,b,c){var s,r,q=this,p=q.b
if(p instanceof A.aK){s=p.f.q(a)
if(0>=s.length)return A.a(s,0)
s=s[0]>0}else s=!1
if(s){A.hp(p,a,b,c)
return}r=q.jV(a)
p=q.x
A.od(r,r.length/6|0,p,p,q.y,b,c,!1,1,0,0,1,0,0,!1)}}
A.jQ.prototype={
$2(a,b){var s,r,q,p,o,n=this.b,m=this.a,l=m.a
n.$flags&2&&A.d(n)
s=n.length
if(!(l>=0&&l<s))return A.a(n,l)
n[l]=a
r=l+1
if(!(r<s))return A.a(n,r)
n[r]=b
r=l+2
q=l+3
p=l+4
o=l+5
if(!(o<s))return A.a(n,o)
n[o]=0
if(!(p<s))return A.a(n,p)
n[p]=0
if(!(q<s))return A.a(n,q)
n[q]=0
if(!(r<s))return A.a(n,r)
n[r]=0
m.a=l+6},
$S:14}
A.jO.prototype={
$8(a,b,c,d,e,f,g,h){var s,r=this.b,q=this.a,p=q.a,o=p-2
r.$flags&2&&A.d(r)
s=r.length
if(!(o>=0&&o<s))return A.a(r,o)
r[o]=a-g;--p
if(!(p>=0&&p<s))return A.a(r,p)
r[p]=b-h
this.c.$2(e,f)
q=q.a
p=q-4
if(!(p>=0&&p<s))return A.a(r,p)
r[p]=c-e
q-=3
if(!(q>=0&&q<s))return A.a(r,q)
r[q]=d-f},
$S:15}
A.jP.prototype={
$0(){},
$S:0}
A.ay.prototype={
df(a){var s,r,q,p,o,n=this,m=n.at
if(m!==a)m=(n.y&1)!==0&&!isNaN(m)
else m=!0
if(m)return
n.at=a
s=n.a.q(a)
r=n.f
q=n.r
m=r==null
p=m||q==null?n.b.q(a):null
if(m){if(0>=p.length)return A.a(p,0)
m=p[0]}else{m=r.q(a)
if(0>=m.length)return A.a(m,0)
m=m[0]}o=s.length
if(0>=o)return A.a(s,0)
n.Q=m-s[0]
if(q==null){if(1>=p.length)return A.a(p,1)
m=p[1]}else{m=q.q(a)
if(0>=m.length)return A.a(m,0)
m=m[0]}if(1>=o)return A.a(s,1)
n.as=m-s[1]},
ee(b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=this,a9=a8.at
if(a9!==b0)a9=(a8.y&1)!==0&&!isNaN(a9)
else a9=!0
if(a9){a9=a8.z
a9.toString
return a9}a8.at=b0
s=a8.z
if(s==null)s=a8.z=new Float64Array(6)
r=a8.a.q(b0)
q=a8.b.q(b0)
p=a8.c.q(b0)
a9=a8.d.q(b0)
if(0>=a9.length)return A.a(a9,0)
o=a9[0]
a9=Math.abs(o)<0.00001
n=a9?1:Math.cos(o*3.141592653589793/180)
m=a9?0:Math.sin(o*3.141592653589793/180)
a9=p.length
if(0>=a9)return A.a(p,0)
l=p[0]/100
if(1>=a9)return A.a(p,1)
k=p[1]/100
s.$flags&2&&A.d(s)
a9=s.length
if(0>=a9)return A.a(s,0)
s[0]=n*l
if(1>=a9)return A.a(s,1)
s[1]=m*l
if(2>=a9)return A.a(s,2)
s[2]=-m*k
if(3>=a9)return A.a(s,3)
s[3]=n*k
j=a8.w
if(j==null)i=0
else{h=j.q(b0)
if(0>=h.length)return A.a(h,0)
i=h[0]}if(i!==0){g=a8.x
if(g==null)h=0
else{h=g.q(b0)
if(0>=h.length)return A.a(h,0)
h=h[0]}f=(90-h)*3.141592653589793/180
e=Math.cos(f)
d=Math.sin(f)
c=Math.tan(i*3.141592653589793/180)
h=c*e
b=h*d
a=1+b
a0=-c*d*d
a1=h*e
a2=1-b
s[0]=(n*a-m*a0)*l
s[1]=(m*a+n*a0)*l
s[2]=(n*a1-m*a2)*k
s[3]=(m*a1+n*a2)*k}a3=a8.f
a4=a8.r
if(a3==null){if(0>=q.length)return A.a(q,0)
h=q[0]}else{h=a3.q(b0)
if(0>=h.length)return A.a(h,0)
h=h[0]}b=s[0]
a5=r.length
if(0>=a5)return A.a(r,0)
a6=r[0]
a7=s[2]
if(1>=a5)return A.a(r,1)
a5=r[1]
if(4>=a9)return A.a(s,4)
s[4]=h-b*a6-a7*a5
if(a4==null){if(1>=q.length)return A.a(q,1)
h=q[1]}else{h=a4.q(b0)
if(0>=h.length)return A.a(h,0)
h=h[0]}b=s[1]
a5=r[0]
a6=s[3]
a7=r[1]
if(5>=a9)return A.a(s,5)
s[5]=h-b*a5-a6*a7
return s},
l2(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.y
if((b&8)!==0)return a
if((b&2)!==0){c.df(a0)
b=c.Q
if(Math.abs(b)<0.00001&&Math.abs(c.as)<0.00001)b=a
else{s=c.as
s=new A.bs(a.a+b,a.b+s,a.c+b,a.d+s)
b=s}return b}r=c.ee(a0)
q=r[0]
p=r[1]
o=r[2]
n=r[3]
b=a.a
s=a.c
m=(b+s)*0.5
l=a.b
k=a.d
j=(l+k)*0.5
i=(s-b)*0.5
h=(k-l)*0.5
g=q*m+o*j+r[4]
f=p*m+n*j+r[5]
e=Math.abs(q)*i+Math.abs(o)*h
d=Math.abs(p)*i+Math.abs(n)*h
return new A.bs(g-e,f-d,g+e,f+d)},
el(a,b,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.y
if((c&8)!==0){a3.$flags&2&&A.d(a3)
a3[0]=a
a3[1]=b
a3[2]=a0
a3[3]=a1
return}if((c&2)!==0){d.df(a2)
c=d.Q
s=Math.abs(c)<0.00001&&Math.abs(d.as)<0.00001
r=a3.$flags|0
if(s){r&2&&A.d(a3)
a3[0]=a
a3[1]=b
a3[2]=a0
a3[3]=a1}else{r&2&&A.d(a3)
a3[0]=a+c
s=d.as
a3[1]=b+s
a3[2]=a0+c
a3[3]=a1+s}return}q=d.ee(a2)
p=q[0]
o=q[1]
n=q[2]
m=q[3]
l=(a+a0)*0.5
k=(b+a1)*0.5
j=(a0-a)*0.5
i=(a1-b)*0.5
h=p*l+n*k+q[4]
g=o*l+m*k+q[5]
f=Math.abs(p)*j+Math.abs(n)*i
e=Math.abs(o)*j+Math.abs(m)*i
a3.$flags&2&&A.d(a3)
a3[0]=h-f
a3[1]=g-e
a3[2]=h+f
a3[3]=g+e}}
A.ax.prototype={
gN(){var s,r,q=this,p=q.f
if(p===$){s=!1
if(q.a.c.a!=null)if(q.c.a!=null){r=q.e
r=r==null?null:r.a!=null
r=r!==!1
s=r}p=q.f=s}return p},
gcA(){if(!this.d){var s=this.b
s=s==="a"||s==="i"||s==="f"}else s=!1
return s}}
A.h7.prototype={
dU(a){var s=this.c
return 255-A.aF((255-(B.b.fT(s,a)&255))*(s>>>24))}}
A.h5.prototype={}
A.ap.prototype={
gaS(){var s,r,q,p,o,n=this,m=n.dx
if(m!==0)return m
s=n.db
m=s==null
if(m||s.dx!==0){m=m?null:s.dx
return n.eE(m==null?1:m)}r=A.i([n],t.k)
q=s
for(;;){m=q==null
if(!(!m&&q.dx===0))break
B.a.k(r,q)
q=q.db}p=m?null:q.dx
if(p==null)p=1
for(o=r.length-1;o>=0;--o){if(!(o<r.length))return A.a(r,o)
p=r[o].eE(p)}return p},
eE(a){var s,r=this,q=null,p=r.a.y
if((p&1)===0)a|=2
if((p&4)===0)a|=4
if((p&8)===0)a|=8
if((a&16)===0){s=!0
if((p&16)!==0){p=r.x
p=p==null?q:p.a!=null
if(p!==!1){p=r.b
p=p==null?q:p.gN()
if(p!==!1){p=r.at
if(p==null)p=q
else p=p.a.a!=null&&p.b.a!=null
if(p!==!1){p=r.z
p=p==null?q:B.a.b9(p,new A.jD())
p=p===!1}else p=s}else p=s}else p=s}else p=s}else p=!1
return r.dx=p?a|16:a},
gN(){var s,r,q=this,p=q.dy
if(p===$){if((q.gaS()&16)===0){s=q.f
s=s==null?null:s.gN()
r=s!==!1}else r=!1
q.dy!==$&&A.b0()
p=q.dy=r}return p},
hn(a){var s,r=this,q=r.x
if(q!=null){q=q.q(a)
if(0>=q.length)return A.a(q,0)
q=q[0]
s=r.f.r
s===$&&A.J()
s=q*s
q=s}else q=(a-r.r)/r.w
return q},
c3(a,b,c,d){var s,r,q,p,o,n=this
if(!n.e)s=n.b==null&&n.f==null
else s=!0
if(s)return!0
if(a>=b)return!0
s=n.d
if(!(a>=s)){r=n.c
q=c?b<r:b<=r}else q=!0
if(q)return!0
if(a>=n.c)p=c?b<s:b<=s
else p=!1
if(!p)return!1
if((n.gaS()&16)!==0)return!1
s=n.f
if(s!=null){r=n.x
if(r!=null)return r.a!=null
r=n.w
if(r>0){o=n.r
return s.c3((a-o)/r,(b-o)/r,c,d)}o=n.r
return s.c3((b-o)/r,(a-o)/r,d,c)}return!0},
ge6(){var s,r=this,q=r.fr
if(q===$){s=r.z
s=s==null?null:B.a.b_(s,new A.jE())
r.fr!==$&&A.b0()
q=r.fr=s===!0}return q},
gkA(){var s,r=this,q=r.fx
if(q===$){s=r.z
s=s==null?null:B.a.b9(s,new A.jF())
r.fx!==$&&A.b0()
q=r.fx=s===!0}return q},
aP(a8,a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7=this
if(!a7.cW(a8))return!1
if(a7.f==null&&a7.gN()&&!isNaN(a7.k2)||a7.k2===a8){if(!a7.k3)return!1
s=a7.k4
a9.$flags&2&&A.d(a9)
a9[0]=s
a9[1]=a7.ok
a9[2]=a7.p1
a9[3]=a7.p2
return!0}a7.k2=a8
r=a7.b
q=r!=null&&r.b1(a8,a9,b0)
if(q){p=a9[0]
o=a9[1]
n=a9[2]
m=a9[3]}else{p=0
o=0
n=0
m=0}l=a7.f
if(l!=null&&l.aP(a7.hn(a8),a9,b0))if(!q){p=a9[0]
o=a9[1]
n=a9[2]
m=a9[3]
q=!0}else{k=a9[0]
if(k<p)p=k
s=a9[1]
if(s<o)o=s
j=a9[2]
if(j>n)n=j
i=a9[3]
if(i>m)m=i}if(!q)return a7.k3=!1
h=a7.z
if(h!=null)s=h.length===1&&B.a.gak(h).gcA()||B.a.b9(h,new A.jG())
else s=!1
if(s){for(g=!1,f=0,e=0,d=0,c=0,b=0;b<h.length;++b){a=h[b]
if(!a.d){s=a.b
s=s==="a"||s==="i"||s==="f"}else s=!1
if(s)a.a.hP(a8,b0)
if(s){s=a.e
if(s==null)a0=null
else{s=s.q(a8)
if(0>=s.length)return A.a(s,0)
s=s[0]
a0=s}if(a0==null)a0=0
a1=a0>0?a0:0
a2=b0[0]-a1
a3=b0[1]-a1
a4=b0[2]+a1
a5=b0[3]+a1
if(!g){c=a5
d=a4
e=a3
f=a2
g=!0}else{if(a2<f)f=a2
if(a3<e)e=a3
if(a4>d)d=a4
if(a5>c)c=a5}}}if(g){if(f>p)p=f
if(e>o)o=e
if(d<n)n=d
if(c<m)m=c
if(p>=n||o>=m)return a7.k3=!1}}for(a6=a7;a6!=null;a6=a6.db){a6.a.el(p,o,n,m,a8,a9)
p=a9[0]
o=a9[1]
n=a9[2]
m=a9[3]}a7.k3=!0
a7.k4=p
a7.ok=o
a7.p1=n
a7.p2=m
a9.$flags&2&&A.d(a9)
if(0>=4)return A.a(a9,0)
a9[0]=p
if(1>=4)return A.a(a9,1)
a9[1]=o
if(2>=4)return A.a(a9,2)
a9[2]=n
if(3>=4)return A.a(a9,3)
a9[3]=m
return!0},
cW(a){var s,r=this
if(!r.e)s=(r.b!=null||r.f!=null)&&a>=r.c&&a<r.d
else s=!1
return s},
hG(a,b){var s=this.a.e.q(a)
if(0>=s.length)return A.a(s,0)
return B.b.L(B.d.I(b*A.aV(s[0])/100),0,255)},
c6(a){var s,r=this.z,q=!1
if(r!=null){s=r.length
if(s===1){if(0>=s)return A.a(r,0)
q=r[0].gcA()}}if(q){if(0>=r.length)return A.a(r,0)
q=r[0].c.q(a)
if(0>=q.length)return A.a(q,0)
return B.b.L(B.d.V(A.nJ(q[0])*255/100),0,255)}return 255},
hu(a,b){return B.d.V(this.hG(a,b)*this.c6(a)/255)},
j_(a){var s,r,q,p=this.z
if(p==null||p.length===0)return!1
s=p.length
if(s===1){if(0>=s)return A.a(p,0)
s=p[0].gcA()}else s=!1
if(s)return!1
for(r=0;r<p.length;++r){q=p[r]
if(q.b==="n")continue
s=q.c.q(a)
if(0>=s.length)return A.a(s,0)
if(A.aV(s[0])<100)return!0}return!1}}
A.jD.prototype={
$1(a){return t.J.a(a).gN()},
$S:3}
A.jE.prototype={
$1(a){return t.J.a(a).b!=="n"},
$S:3}
A.jF.prototype={
$1(a){t.J.a(a)
return a.b==="n"||a.gN()},
$S:3}
A.jG.prototype={
$1(a){t.J.a(a)
return a.b==="a"&&!a.d},
$S:3}
A.jy.prototype={}
A.M.prototype={
gal(){var s=this.a
return t.j.b(s)?J.aa(s):1},
bl(a){var s=this.a
return t.j.b(s)?J.O(t.u.a(s),a):t.n.a(s)},
gi0(){var s=this.a
return t.j.b(s)?t.u.a(s):A.i([t.n.a(s)],t.o)},
gcC(){var s=this.b
return t.j.b(s)?s.length:1},
ki(a){var s=this.b
if(t.j.b(s)){t.R.a(s)
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}else t.p.a(s)
return s},
ep(a){var s,r,q,p,o
t.oI.a(a)
s=this.a
if(t.j.b(s)){t.u.a(s)
for(r=J.A(s),q=0;q<r.gl(s);++q){p=r.h(s,q)
if(p instanceof A.L){o=p.a
while(o instanceof A.L)o=o.a
r.j(s,q,o)
p=o}a.$1(p)}}else{t.n.a(s)
if(s instanceof A.L){o=s.a
while(o instanceof A.L)o=o.a
this.a=o
p=o}else p=s
a.$1(p)}},
bt(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=e.gal()
for(s=t.n,r=t.j,q=t.u,p=!1,o=!1,n=!0,m=!0,l=0;l<d;++l){k=e.a
j=r.b(k)?J.O(q.a(k),l):s.a(k)
if(!p)if(j instanceof A.M){if((j.d&1)===0)j.bt()
k=(j.d&2)!==0}else k=!0
else k=!1
if(k)p=!0
if(!o&&A.d_(j))o=!0
if(n&&!j.gN())n=!1
if(m&&!j.gao())m=!1}i=n&&(e.c.y&16)!==0
if(i){h=e.gcC()
s=e.b
q=t.p
r=r.b(s)
k=t.R
l=0
for(;;){if(!(l<h)){i=!0
break}if(r){k.a(s)
if(!(l<s.length))return A.a(s,l)
g=s[l]}else{q.a(s)
g=s}if(!g.gN()){i=!1
break}++l}}f=p?3:1
if(o)f|=4
if(i)f|=8
if(m&&(e.c.y&1)!==0)f|=16
e.d|=f},
gkz(){if((this.d&1)===0)this.bt()
return(this.d&2)!==0},
gN(){if((this.d&1)===0)this.bt()
return(this.d&8)!==0},
gao(){if((this.d&1)===0)this.bt()
return(this.d&16)!==0},
gcZ(){var s=this.e
return s==null?this.e=this.f2():s},
f2(){var s,r,q,p,o,n,m,l=this,k=l.gcC()
if(k===0)return B.J
if(k===1){s=l.ki(0)
if(s instanceof A.M&&(s.c.y&40)===40)r=s.gcZ()
else{r=l.b
r=t.j.b(r)?t.R.a(r):A.i([t.p.a(r)],t.Q)}return r}q=t.R.a(l.b)
for(r=q.length,p=null,o=0;o<k;++o){if(!(o<r))return A.a(q,o)
n=q[o]
if(n instanceof A.M&&(n.c.y&40)===40){if(p==null)p=B.a.aC(q,0,o)
m=n.e
B.a.av(p,m==null?n.e=n.f2():m)}else if(p!=null)B.a.k(p,n)}return p==null?q:p},
gex(){var s,r,q=this,p=q.d
if((p&32)!==0)return q.f
q.d=p|32
s=q.gcZ()
if(s.length!==1)return q.f=null
r=B.a.gak(s)
A:{if(r instanceof A.al){p=r
break A}if(r instanceof A.M){p=r.gex()
break A}p=null
break A}return q.f=p},
aB(a){var s,r,q,p,o,n,m,l=this,k=l.r
if(k==null)k=l.r=new A.jy()
if(l.gao()&&!isNaN(k.f))return k.d
if(k.f===a)return k.d
k.f=a
s=l.gal()
for(r=t.n,q=t.j,p=t.u,o=null,n=0;n<s;++n){m=l.a
o=A.m5(o,(q.b(m)?J.O(p.a(m),n):r.a(m)).aB(a))}if(o==null)return k.d=null
return k.d=l.c.l2(o,a)},
b1(a,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this.c,b=c.e.q(a)
if(0>=b.length)return A.a(b,0)
if(A.aV(b[0])<=0)return!1
s=this.gcC()
for(b=t.ct,r=this.b,q=t.p,p=t.j.b(r),o=t.R,n=!1,m=0,l=0,k=0,j=0,i=0;i<s;++i){if(p){o.a(r)
if(!(i<r.length))return A.a(r,i)
h=r[i]}else{q.a(r)
h=r}if(h instanceof A.al?h.b1(a,a0,a1):b.a(h).b1(a,a0,a1))if(!n){m=a0[0]
l=a0[1]
k=a0[2]
j=a0[3]
n=!0}else{g=a0[0]
if(g<m)m=g
f=a0[1]
if(f<l)l=f
e=a0[2]
if(e>k)k=e
d=a0[3]
if(d>j)j=d}}if(!n)return!1
c.el(m,l,k,j,a,a0)
return!0},
$icP:1,
$iI:1}
A.aZ.prototype={
gN(){var s,r=this,q=r.d
if(q===$){s=B.a.b9(r.a,new A.jJ())
r.d!==$&&A.b0()
r.d=s
q=s}return q},
gao(){var s,r=this,q=r.e
if(q===$){s=B.a.b9(r.a,new A.jI())
r.e!==$&&A.b0()
r.e=s
q=s}return q},
aB(a){var s,r,q,p,o,n,m,l,k,j=this
if(j.gao()&&!isNaN(j.x))return j.w
if(j.x===a)return j.w
j.x=a
s=j.a
r=s.length
if(r===0)return j.w=null
if(r===1){q=j.b
if(q===3||q===4)s=null
else{if(0>=r)return A.a(s,0)
s=s[0].aB(a)}return j.w=s}q=j.b
if(q===3){if(0>=r)return A.a(s,0)
return j.w=s[0].aB(a)}if(q===4){if(0>=r)return A.a(s,0)
p=s[0].aB(a)
if(p==null)return j.w=null
for(o=1;o<s.length;++o){n=s[o].aB(a)
if(n==null)return j.w=null
r=Math.max(p.a,n.a)
q=Math.max(p.b,n.b)
m=Math.min(p.c,n.c)
l=Math.min(p.d,n.d)
p=new A.bs(r,q,m,l)
if(r>=m||q>=l)return j.w=null}return j.w=p}for(k=null,o=0;o<s.length;++o)k=A.m5(k,s[o].aB(a))
return j.w=k},
$iI:1}
A.jJ.prototype={
$1(a){return t.n.a(a).gN()},
$S:2}
A.jI.prototype={
$1(a){return t.n.a(a).gao()},
$S:2}
A.jx.prototype={}
A.ba.prototype={
gao(){return this.gN()},
hP(a,b){var s,r,q=this.a
if(q!=null){s=q.c
if(s!=null)r=this.gN()&&!isNaN(q.d)||q.d===a
else r=!1
if(r){r=s.a
b.$flags&2&&A.d(b)
b[0]=r
b[1]=s.b
b[2]=s.c
b[3]=s.d
return!0}}this.bX(a,b)
return!0},
aB(a){var s=this,r=s.a
if(r==null)r=s.a=new A.jx()
if(s.gN()&&!isNaN(r.d))return r.c
if(r.d===a)return r.c
r.d=a
return r.c=s.bW(a)},
$iI:1}
A.iG.prototype={}
A.ao.prototype={
gN(){return this.c.a!=null},
bW(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.c.q(a),f=g.length
if(f===0)return B.bo
if(0>=f)return A.a(g,0)
s=g[0]
if(1>=f)return A.a(g,1)
r=g[1]
for(q=r,p=s,o=0;o<f;o+=6){n=g[o]
m=o+1
if(!(m<f))return A.a(g,m)
l=g[m]
m=o+2
if(!(m<f))return A.a(g,m)
k=n+g[m]
m=o+3
if(!(m<f))return A.a(g,m)
j=l+g[m]
m=o+4
if(!(m<f))return A.a(g,m)
i=n+g[m]
m=o+5
if(!(m<f))return A.a(g,m)
h=l+g[m]
if(n<s)s=n
if(n>p)p=n
if(l<r)r=l
if(l>q)q=l
if(k<s)s=k
if(k>p)p=k
if(j<r)r=j
if(j>q)q=j
if(i<s)s=i
if(i>p)p=i
if(h<r)r=h
if(h>q)q=h}return new A.bs(s,r,p,q)},
bX(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.c,f=g.q(a),e=g.ghV(),d=this.b
if(d==null)d=this.b=new A.iG()
if(d.a===e){g=d.b
b.$flags&2&&A.d(b)
b[0]=g
b[1]=d.c
b[2]=d.d
b[3]=d.e
return!0}g=f.length
if(g===0){b.$flags&2&&A.d(b)
b[3]=0
b[2]=0
b[1]=0
b[0]=0
return!0}if(0>=g)return A.a(f,0)
s=f[0]
if(1>=g)return A.a(f,1)
r=f[1]
for(q=r,p=s,o=0;o<g;o+=6){n=f[o]
m=o+1
if(!(m<g))return A.a(f,m)
l=f[m]
m=o+2
if(!(m<g))return A.a(f,m)
k=n+f[m]
m=o+3
if(!(m<g))return A.a(f,m)
j=l+f[m]
m=o+4
if(!(m<g))return A.a(f,m)
i=n+f[m]
m=o+5
if(!(m<g))return A.a(f,m)
h=l+f[m]
if(n<s)s=n
if(n>p)p=n
if(l<r)r=l
if(l>q)q=l
if(k<s)s=k
if(k>p)p=k
if(j<r)r=j
if(j>q)q=j
if(i<s)s=i
if(i>p)p=i
if(h<r)r=h
if(h>q)q=h}b.$flags&2&&A.d(b)
if(0>=4)return A.a(b,0)
b[0]=s
d.b=s
b.$flags&2&&A.d(b)
if(1>=4)return A.a(b,1)
b[1]=r
d.c=r
b.$flags&2&&A.d(b)
if(2>=4)return A.a(b,2)
b[2]=p
d.d=p
b.$flags&2&&A.d(b)
if(3>=4)return A.a(b,3)
b[3]=q
d.e=q
d.a=e
return!0}}
A.aK.prototype={
gN(){return this.d.a!=null&&this.e.a!=null&&this.f.a!=null},
bW(a){var s,r,q,p=this.d.q(a),o=this.e.q(a),n=o.length
if(0>=n)return A.a(o,0)
s=Math.abs(o[0]*0.5)
if(1>=n)return A.a(o,1)
r=Math.abs(o[1]*0.5)
n=p.length
if(0>=n)return A.a(p,0)
q=p[0]
if(1>=n)return A.a(p,1)
n=p[1]
return new A.bs(q-s,n-r,q+s,n+r)},
bX(a,b){var s,r,q,p=this.d.q(a),o=this.e.q(a),n=o.length
if(0>=n)return A.a(o,0)
s=Math.abs(o[0]*0.5)
if(1>=n)return A.a(o,1)
r=Math.abs(o[1]*0.5)
n=p.length
if(0>=n)return A.a(p,0)
q=p[0]
b.$flags&2&&A.d(b)
b[0]=q-s
if(1>=n)return A.a(p,1)
b[1]=p[1]-r
b[2]=p[0]+s
b[3]=p[1]+r
return!0}}
A.bd.prototype={
gN(){var s,r=this,q=!1
if(r.d.a!=null)if(r.e.a!=null)if(r.f.a!=null)if(r.r.a!=null)if(r.w.a!=null){s=r.x
s=s==null?null:s.a!=null
if(s!==!1){q=r.y
q=q==null?null:q.a!=null
q=q!==!1}}return q},
bW(a){var s,r,q,p=this,o=p.e.q(a),n=p.r.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]
s=p.w.q(a)
if(0>=s.length)return A.a(s,0)
r=Math.abs(n)*(1+Math.abs(s[0]*0.01)*0.5)
if(p.b){n=p.x
if(n==null)n=null
else{n=n.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]}if(n==null)n=0
s=p.y
if(s==null)s=null
else{s=s.q(a)
if(0>=s.length)return A.a(s,0)
s=s[0]}if(s==null)s=0
q=Math.abs(n)*(1+Math.abs(s)*0.01*0.5)
if(q>r)r=q}n=o.length
if(0>=n)return A.a(o,0)
s=o[0]
if(1>=n)return A.a(o,1)
n=o[1]
return new A.bs(s-r,n-r,s+r,n+r)},
bX(a,b){var s,r,q,p=this,o=p.e.q(a),n=p.r.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]
s=p.w.q(a)
if(0>=s.length)return A.a(s,0)
r=Math.abs(n)*(1+Math.abs(s[0]*0.01)*0.5)
if(p.b){n=p.x
if(n==null)n=null
else{n=n.q(a)
if(0>=n.length)return A.a(n,0)
n=n[0]}if(n==null)n=0
s=p.y
if(s==null)s=null
else{s=s.q(a)
if(0>=s.length)return A.a(s,0)
s=s[0]}if(s==null)s=0
q=Math.abs(n)*(1+Math.abs(s)*0.01*0.5)
if(q>r)r=q}n=o.length
if(0>=n)return A.a(o,0)
s=o[0]
b.$flags&2&&A.d(b)
b[0]=s-r
if(1>=n)return A.a(o,1)
b[1]=o[1]-r
b[2]=o[0]+r
b[3]=o[1]+r
return!0},
f5(d6,d7,d8,d9,e0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4=this,d5=t.gJ
d5.a(d7)
d5.a(d8)
t.n0.a(d9)
t.O.a(e0)
s=d4.e.q(d6)
d5=s.length
if(0>=d5)return A.a(s,0)
r=s[0]
if(1>=d5)return A.a(s,1)
q=s[1]
d5=d4.f.q(d6)
if(0>=d5.length)return A.a(d5,0)
p=d5[0]
d5=d4.r.q(d6)
if(0>=d5.length)return A.a(d5,0)
o=d5[0]
d5=d4.w.q(d6)
if(0>=d5.length)return A.a(d5,0)
n=d5[0]
d5=d4.d.q(d6)
if(0>=d5.length)return A.a(d5,0)
m=d5[0]
if(isFinite(m))l=B.d.L(m,1,1024)
else l=m>0?1024:1
if(d4.b){d5=d4.x
if(d5==null)k=null
else{d5=d5.q(d6)
if(0>=d5.length)return A.a(d5,0)
d5=d5[0]
k=d5}if(k==null)k=0
d5=d4.y
if(d5==null)j=null
else{d5=d5.q(d6)
if(0>=d5.length)return A.a(d5,0)
d5=d5[0]
j=d5}if(j==null)j=0
i=(p-90)*3.141592653589793/180
h=6.283185307179586/l
if(d4.c)h*=-1
g=h/2
f=l-Math.floor(l)
e=f<0.0001||f>0.9999?0:f
d5=e===0
d=!d5
if(d)i+=g*(1-e)
c=j/100
b=n/100
a=Math.sin(i)
a0=Math.cos(i)
if(d){a1=k+e*(o-k)
a2=r+a1*a0
a3=q+a1*a
d7.$2(a2,a3)
i+=h*e/2}else{a2=r+o*a0
a3=q+o*a
d7.$2(a2,a3)
i+=g
a1=0}a4=d5?o:a1
a5=B.d.bz(l)*2
for(d5=Math.abs(c)<=0.0001,a6=a1!==0,a7=a5-2,a8=h*e/2,a9=a5-1,b0=Math.abs(b)<=0.0001,b1=!1,b2=0;b2<a5;++b2,a4=b3,a0=b6,a=b5,a3=b8,a2=b7){b3=b1?o:k
b4=a6&&b2===a7?a8:g
if(a6&&b2===a9)b3=a1
b5=Math.sin(i)
b6=Math.cos(i)
b7=r+b3*b6
b8=q+b3*b5
if(d5&&b0)d8.$2(b7,b8)
else{b9=A.kj(a,a0,a4)
c0=A.kj(b5,b6,b3)
c1=b1?c:b
c2=b1?b:c
c3=b1?k:o
c4=b1?o:k
c5=c3*c1*0.47829
c6=c5*b9.a
c7=c5*b9.b
c5=c4*c2*0.47829
c8=c5*c0.a
c9=c5*c0.b
if(d)if(b2===0){c6*=e
c7*=e}else if(b2===a9){c8*=e
c9*=e}d9.$8(a2-c6,a3-c7,b7+c8,b8+c9,b7,b8,a2,a3)}i+=b4
b1=!b1}e0.$0()}else{d0=B.d.b0(l)
i=(p-90)*3.141592653589793/180
h=6.283185307179586/d0
if(d4.c)h*=-1
d1=n/100
a=Math.sin(i)
a0=Math.cos(i)
a2=r+o*a0
a3=q+o*a
d7.$2(a2,a3)
i+=h
for(d5=Math.abs(d1)>0.0001,d=o*d1*0.25,b2=0;b2<d0;++b2,a3=b8,a2=b7,a0=b6,a=b5){b5=Math.sin(i)
b6=Math.cos(i)
b7=r+o*b6
b8=q+o*b5
if(d5){d2=A.kj(a,a0,o)
d3=A.kj(b5,b6,o)
d9.$8(a2-d*d2.a,a3-d*d2.b,b7+d*d3.a,b8+d*d3.b,b7,b8,a2,a3)}else d8.$2(b7,b8)
i+=h}e0.$0()}}}
A.al.prototype={
gal(){var s=this.a
return t.j.b(s)?J.aa(s):1},
bl(a){var s=this.a
return t.j.b(s)?J.O(t.u.a(s),a):t.n.a(s)},
ep(a){var s,r,q,p,o
t.oI.a(a)
s=this.a
if(t.j.b(s)){t.u.a(s)
for(r=J.A(s),q=0;q<r.gl(s);++q){p=r.h(s,q)
if(p instanceof A.L){o=p.a
while(o instanceof A.L)o=o.a
r.j(s,q,o)
p=o}a.$1(p)}}else{t.n.a(s)
if(s instanceof A.L){o=s.a
while(o instanceof A.L)o=o.a
this.a=o
p=o}else p=s
a.$1(p)}},
dj(){var s,r,q,p,o,n,m,l,k,j=this,i=j.gal()
for(s=t.n,r=t.j,q=t.u,p=!0,o=!1,n=0;n<i;++n){m=j.a
l=r.b(m)?J.O(q.a(m),n):s.a(m)
if(p&&!l.gao())p=!1
if(!o&&A.d_(l))o=!0}k=p?192:64
if(o)k|=256
s=!1
if(p)if((j.f&1)===0||j.d.a!=null){s=j.x
s=s==null?null:s.gN()
s=s!==!1}if(s)k|=512
j.f=(j.f|k)>>>0},
gfW(){if((this.f&64)===0)this.dj()
return(this.f&128)!==0},
ge9(){if((this.f&64)===0)this.dj()
return(this.f&512)!==0},
gjE(){var s=this,r=s.f
if((r&1024)!==0)return s.z
s.f=(r|1024)>>>0
return s.z=s.iR(0)},
di(){var s,r=this
r.f=(r.f|2048)>>>0
if(r.x!=null||r.gal()!==1)return
s=r.bl(0)
while(s instanceof A.L)s=s.a
if((r.f&1)!==0){if(s instanceof A.ao&&!s.gN()&&!s.f)r.Q=s
return}if(s instanceof A.ao){if(s.gN()||!s.f)r.Q=s}else if((s instanceof A.aK||s instanceof A.bd)&&s.gN())r.Q=s},
gez(){var s,r=this.f
if((r&1)!==0)return null
if((r&2048)===0)this.di()
s=this.Q
return s!=null&&s.gN()?s:null},
gkj(){var s,r=this.f
if((r&1)!==0)return null
if((r&2048)===0)this.di()
s=this.Q
return s instanceof A.ao&&!s.gN()?s:null},
gk0(){var s,r=this.f
if((r&1)===0)return null
if((r&2048)===0)this.di()
s=this.Q
return s instanceof A.ao?s:null},
iR(a){var s,r,q,p,o,n,m=this.gal()
for(s=t.n,r=t.j,q=t.u,p=null,o=0;o<m;++o){n=this.a
p=A.m5(p,(r.b(n)?J.O(q.a(n),o):s.a(n)).aB(a))}return p},
gN(){var s,r,q,p=this,o=null,n=!1
if(p.gfW())if(p.b.a!=null)if(p.c.a!=null)if(p.d.a!=null){s=p.w
if(s==null)s=o
else{r=!1
if(s.c.a!=null)if(s.d.a!=null)if(s.e.a!=null)if(s.w){q=s.f
q=q==null?o:q.a!=null
if(q!==!1){s=s.r
s=s==null?o:s.a!=null
s=s!==!1}else s=r}else s=!0
else s=r
else s=r
else s=r}if(s!==!1){n=p.x
n=n==null?o:n.gN()
n=n!==!1}}return n},
b1(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a.c.q(a1)
if(0>=a0.length)return A.a(a0,0)
if(A.aV(a0[0])<=0)return!1
if((a.f&1)!==0){a0=a.d.q(a1)
if(0>=a0.length)return A.a(a0,0)
s=a0[0]
if(s<=0)return!1
r=(a.f>>>4&3)===1?Math.max(1.42,a.r):1.42
q=s*0.5*r+1}else q=0
if(a.gfW()){p=a.gjE()
if(p==null)return!1
a0=p.a
a2.$flags&2&&A.d(a2)
a2[0]=a0-q
a2[1]=p.b-q
a2[2]=p.c+q
a2[3]=p.d+q
return!0}o=a.gal()
if(o===1){if(!A.cr(a.bl(0),a1,a2,a3))return!1
if(q!==0){a0=a2[0]
a2.$flags&2&&A.d(a2)
a2[0]=a0-q
a2[1]=a2[1]-q
a2[2]=a2[2]+q
a2[3]=a2[3]+q}return!0}for(a0=t.n,n=t.j,m=t.u,l=!1,k=0,j=0,i=0,h=0,g=0;g<o;++g){f=a.a
if(!A.cr(n.b(f)?J.O(m.a(f),g):a0.a(f),a1,a2,a3))continue
e=a2[0]
d=a2[1]
c=a2[2]
b=a2[3]
if(!l){h=b
i=c
j=d
k=e
l=!0}else{if(e<k)k=e
if(d<j)j=d
if(c>i)i=c
if(b>h)h=b}}if(!l)return!1
a2.$flags&2&&A.d(a2)
if(0>=4)return A.a(a2,0)
a2[0]=k-q
if(1>=4)return A.a(a2,1)
a2[1]=j-q
if(2>=4)return A.a(a2,2)
a2[2]=i+q
if(3>=4)return A.a(a2,3)
a2[3]=h+q
return!0},
$icP:1}
A.hh.prototype={}
A.hg.prototype={}
A.jW.prototype={
aq(a){this.ch.y+=a
if((this.f+=a)>2e5)throw A.b(B.c)},
p(){var s,r,q=this,p=q.a,o=q.b,n=q.d
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r!==32&&r!==9&&r!==10&&r!==13)break;++n}q.d=n},
F(a){var s,r=this,q=r.d
if(q<r.b){s=r.a
if(!(q>=0&&q<s.length))return A.a(s,q)
s=s[q]!==a}else s=!0
if(s)throw A.b(B.c)
r.d=q+1},
dB(){var s,r,q,p=this,o=p.a,n=p.b,m=p.d
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]!==34}else s=!0
if(s)throw A.b(B.c);++m
for(s=o.length;m<n;){r=m+1
if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
if(q===34){p.d=r
return}if(q===92){if(r>=n)throw A.b(B.c)
m=r+1}else{if(q<32)throw A.b(B.c)
m=r}}throw A.b(B.c)},
a9(){var s,r=this.a,q=this.d
if(q<this.b){if(!(q>=0&&q<r.length))return A.a(r,q)
s=r[q]!==34}else s=!0
if(s)throw A.b(B.c)
return q+1},
a8(a){var s,r,q,p=this.a,o=this.b
for(s=p.length,r=a;r<o;){if(!(r>=0&&r<s))return A.a(p,r)
q=p[r]
if(q===34){this.d=r+1
return r}if(q===92||q<32)throw A.b(B.c);++r}throw A.b(B.c)},
aY(a,b,c,d,e){var s,r,q,p=!1
if(b-a===3){s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]===c){q=a+1
if(!(q<r))return A.a(s,q)
if(s[q]===d){p=a+2
if(!(p<r))return A.a(s,p)
p=s[p]===e}}}return p},
af(a,b,c){var s,r,q,p,o=c.length
if(b-a!==o)return!1
s=this.a
for(r=s.length,q=0;q<o;++q){p=a+q
if(!(p>=0&&p<r))return A.a(s,p)
if(s[p]!==c.charCodeAt(q))return!1}return!0},
bv(){var s,r,q,p=this,o=p.d,n=o+4,m=p.b,l=!1
if(n<=m){s=p.a
r=s.length
if(!(o>=0&&o<r))return A.a(s,o)
if(s[o]===116){q=o+1
if(!(q<r))return A.a(s,q)
if(s[q]===114){q=o+2
if(!(q<r))return A.a(s,q)
if(s[q]===117){l=o+3
if(!(l<r))return A.a(s,l)
l=s[l]===101}}}}if(l){p.d=n
return!0}l=o+5
s=!1
if(l<=m){m=p.a
r=m.length
if(!(o>=0&&o<r))return A.a(m,o)
if(m[o]===102){q=o+1
if(!(q<r))return A.a(m,q)
if(m[q]===97){q=o+2
if(!(q<r))return A.a(m,q)
if(m[q]===108){o+=3
if(!(o<r))return A.a(m,o)
if(m[o]===115){if(!(n>=0&&n<r))return A.a(m,n)
o=m[n]===101}else o=s}else o=s}else o=s}else o=s}else o=s
if(o){p.d=l
return!1}throw A.b(B.c)},
au(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=s.length
if(!(o>=0&&o<r))return A.a(s,o)
if(s[o]===110){q=o+1
if(!(q<r))return A.a(s,q)
if(s[q]===117){q=o+2
if(!(q<r))return A.a(s,q)
if(s[q]===108){o+=3
if(!(o<r))return A.a(s,o)
o=s[o]===108}else o=m}else o=m}else o=m}else o=m
if(o){p.d=n
return!0}return!1},
X(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=i.b,f=i.d
if(f>=g)throw A.b(B.c)
s=h.length
if(!(f>=0&&f<s))return A.a(h,f)
r=h[f]===45
if(r){q=f+1
if(q>=g)throw A.b(B.c)}else q=f
if(!(q<s))return A.a(h,q)
p=h[q]
if(p<48||p>57)throw A.b(B.c)
o=0
n=0
if(p===48){++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m>=48&&m<=57}else m=!1
if(m)throw A.b(B.c)}else while(q<g){if(!(q<s))return A.a(h,q)
l=h[q]-48
if(l<0||l>9)break
if(n<16)o=o*10+l;++n;++q}if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]===46}else m=!1
k=0
if(m){++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m<48||m>57}else m=!0
if(m)throw A.b(B.c)
while(q<g){if(!(q<s))return A.a(h,q)
l=h[q]-48
if(l<0||l>9)break
if(n<16){o=o*10+l;++k}++n;++q}}if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m===101||m===69}else m=!1
if(m){++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m===43||m===45}else m=!1
if(m)++q
if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m<48||m>57}else m=!0
if(m)throw A.b(B.c)
for(;;){if(q<g){if(!(q<s))return A.a(h,q)
m=h[q]
m=m>=48&&m<=57}else m=!1
if(!m)break;++q}return i.fu(f,q)}if(n>16||o>9007199254740991)return i.fu(f,q)
i.d=q
if(k===0)j=o
else{if(!(k<17))return A.a(B.a4,k)
j=o/B.a4[k]}return r?-j:j},
fu(a,b){var s=A.i5(A.cL(this.a,a,b))
if(s==null||!isFinite(s))throw A.b(B.c)
this.d=b
return s},
fH(){var s=this.X()
if(Math.abs(s)>34028234663852886e22)throw A.b(B.c)
return s},
am(){var s,r,q,p,o,n,m,l=this,k=l.a,j=l.d,i=l.b
if(j>=i)throw A.b(B.c)
s=k.length
if(!(j>=0&&j<s))return A.a(k,j)
r=k[j]===45
if(r){++j
q=j>=i}else q=!1
if(q)throw A.b(B.c)
if(!(j<s))return A.a(k,j)
p=k[j]-48
if(p<0||p>9)throw A.b(B.c);++j
for(q=p!==0,o=p;n=j<i,n;){if(!(j<s))return A.a(k,j)
m=k[j]-48
if(m<0||m>9)break
if(!q||o>900719925474099)throw A.b(B.c)
o=o*10+m;++j}if(o<=9007199254740991)if(n){if(!(j<s))return A.a(k,j)
i=k[j]
i=i===46||(i|32)===101}else i=!1
else i=!0
if(i)throw A.b(B.c)
l.d=j
return r?-o:o},
fU(){var s,r,q,p=this,o=p.a,n=p.b,m=p.d
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]===45}else s=!1
if(s)++m
if(m<n){if(!(m>=0&&m<o.length))return A.a(o,m)
s=o[m]
s=s<48||s>57}else s=!0
if(s)throw A.b(B.c)
r=m+1
s=o.length
if(!(m>=0&&m<s))return A.a(o,m)
if(o[m]===48){if(r<n){if(!(r>=0&&r<s))return A.a(o,r)
q=o[r]
q=q>=48&&q<=57}else q=!1
if(q)throw A.b(B.c)
m=r}else{m=r
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}}if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]===46}else q=!1
if(q){++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q<48||q>57}else q=!0
if(q)throw A.b(B.c)
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}}if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q===101||q===69}else q=!1
if(q){++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q===43||q===45}else q=!1
if(q)++m
if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q<48||q>57}else q=!0
if(q)throw A.b(B.c)
for(;;){if(m<n){if(!(m>=0&&m<s))return A.a(o,m)
q=o[m]
q=q>=48&&q<=57}else q=!1
if(!q)break;++m}}p.d=m},
E(){var s,r,q,p,o,n,m,l=this,k=l.a,j=l.b,i=l.d
if(i>=j)throw A.b(B.c)
s=k.length
if(!(i>=0&&i<s))return A.a(k,i)
r=k[i]
if((r|32)!==123){if(r===34){l.dB()
return}while(++i,i<j){if(!(i<s))return A.a(k,i)
q=k[i]
if(q<=32||q===44||(q|32)===125)break}l.d=i
return}p=l.gff()
if(p!=null){o=A.qs(p,i)
if(o!==0){l.d=i+o
return}}for(n=1;++i,i<j;){if(!(i>=0&&i<s))return A.a(k,i)
q=k[i]
if(q<91&&q!==34)continue
if(q===34)for(;;){++i
if(i<j){if(!(i<s))return A.a(k,i)
r=k[i]!==34}else r=!1
if(!r)break
if(!(i<s))return A.a(k,i)
if(k[i]===92)++i}else{r=q|32
if(r===123){if(p!=null){r=B.b.K(i,5)
if(!(r<p.length))return A.a(p,r)
m=p[r]
o=(m&31)===(i&31)?m>>>5:0
if(o!==0){i+=o-1
continue}}++n}else{if(r===125){--n
r=n===0}else r=!1
if(r){l.d=i+1
return}}}}throw A.b(B.c)},
gff(){var s,r,q=this.cx
if(q===$){s=this.b
if(s<4096||s>2097152)r=null
else r=new Uint16Array(s+31>>>5)
q=this.cx=r}return q},
fL(a){var s,r,q=this.d-a
if(q<32||q>=2048)return
s=this.gff()
if(s==null)return
r=B.b.K(a,5)
if(!(r<s.length))return A.a(s,r)
if(s[r]>>>5<q){s.$flags&2&&A.d(s)
s[r]=(q<<5|a&31)>>>0}},
by(){var s,r,q,p,o,n,m,l=this,k=l.d,j=l.b
if(k>=j)throw A.b(B.c)
s=l.a
r=s.length
if(!(k>=0&&k<r))return A.a(s,k)
q=s[k]
if(q===34){p=k+3
o=!1
if(p<j){j=k+1
if(!(j<r))return A.a(s,j)
if(s[j]===116){k+=2
if(!(k<r))return A.a(s,k)
if(s[k]===109){if(!(p<r))return A.a(s,p)
k=s[p]===34}else k=o}else k=o}else k=o
if(k)l.CW=!0
l.dB()
return}if(q>=48&&q<=57||q===45){l.fU()
return}if(q===116||q===102){l.bv()
return}if(q===110){if(!l.au())throw A.b(B.c)
return}if(q===91){if(++l.e>256)throw A.b(B.c)
l.d=k+1
l.p()
p=l.d
if(p<j){if(!(p>=0&&p<r))return A.a(s,p)
o=s[p]===93}else o=!1
if(o){l.d=p+1;--l.e
return}for(;;){p=l.d
if(p>=j)throw A.b(B.c)
if(!(p>=0&&p<r))return A.a(s,p)
n=s[p]
if(n>=48&&n<=57||n===45)l.fU()
else l.by()
l.p()
p=l.d
if(p>=j)throw A.b(B.c)
if(!(p>=0&&p<r))return A.a(s,p)
m=s[p]
if(m===44){l.d=p+1
l.p()
continue}if(m===93){l.d=p+1
l.fL(k);--l.e
return}throw A.b(B.c)}}if(q===123){if(++l.e>256)throw A.b(B.c);++l.d
l.p()
p=l.d
if(p<j){if(!(p>=0&&p<r))return A.a(s,p)
o=s[p]===125}else o=!1
if(o){l.d=p+1;--l.e
return}for(;;){l.dB()
l.p()
l.F(58)
l.p()
l.by()
l.p()
p=l.d
if(p>=j)throw A.b(B.c)
if(!(p>=0&&p<r))return A.a(s,p)
m=s[p]
if(m===44){l.d=p+1
l.p()
continue}if(m===125){l.d=p+1
l.fL(k);--l.e
return}throw A.b(B.c)}}throw A.b(B.c)},
f0(){var s,r,q=this,p=q.d
if(p>=q.b)throw A.b(B.c)
s=q.a
if(!(p>=0&&p<s.length))return A.a(s,p)
r=s[p]
if(r===110){if(!q.au())throw A.b(B.c)
return}if(r===91){q.d=p+1
q.p()
q.F(93)
return}if(r===123){q.d=p+1
q.p()
q.F(125)
return}if(r===34){q.d=p+1
q.F(34)
return}throw A.b(B.c)},
f1(){var s,r,q=this
if(q.d>=q.b)throw A.b(B.c)
if(q.au())return
s=q.a
r=q.d
if(!(r>=0&&r<s.length))return A.a(s,r)
if(s[r]===102){q.bv()
return}if(q.X()!==0)throw A.b(B.c)},
k8(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=null,a0=b.b,a1=!1
if(a0>=3){s=b.a
r=s.length
if(0>=r)return A.a(s,0)
if(s[0]===239){if(1>=r)return A.a(s,1)
if(s[1]===187){if(2>=r)return A.a(s,2)
a1=s[2]===191}}}if(a1)b.d=3
b.p()
b.F(123)
b.p()
a1=b.d
if(a1<a0){s=b.a
if(!(a1>=0&&a1<s.length))return A.a(s,a1)
a1=s[a1]!==125}else a1=!1
q=a
p=a
o=a
n=a
m=a
l=-1
k=-1
j=-1
if(a1)for(a1=b.a,s=a1.length;;){i=b.a9()
h=b.a8(i)
b.p()
b.F(58)
b.p()
r=h-i
g=r===1
if(g){if(!(i>=0&&i<s))return A.a(a1,i)
f=a1[i]===119}else f=!1
if(f)q=b.X()
else{if(g){if(!(i>=0&&i<s))return A.a(a1,i)
f=a1[i]===104}else f=!1
if(f)p=b.X()
else{r=r===2
f=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===105){f=i+1
if(!(f<s))return A.a(a1,f)
f=a1[f]===112}}if(f)o=b.X()
else{f=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===111){f=i+1
if(!(f<s))return A.a(a1,f)
f=a1[f]===112}}if(f)n=b.X()
else{f=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===102){f=i+1
if(!(f<s))return A.a(a1,f)
f=a1[f]===114}}if(f)m=b.X()
else if(b.aY(i,h,100,100,100))b.f1()
else if(b.af(i,h,"layers")){j=b.d
b.by()}else if(b.af(i,h,"assets")){l=b.d
b.by()}else if(b.af(i,h,"comps")){k=b.d
b.by()}else if(b.af(i,h,"fonts")||b.af(i,h,"chars")||b.af(i,h,"slots")||b.af(i,h,"props"))b.f0()
else{if(g){if(!(i>=0&&i<s))return A.a(a1,i)
g=a1[i]===118}else g=!1
if(!g){g=!1
if(r){if(!(i>=0&&i<s))return A.a(a1,i)
if(a1[i]===110){r=i+1
if(!(r<s))return A.a(a1,r)
r=a1[r]===109}else r=g}else r=g
r=r||b.aY(i,h,116,103,115)||b.af(i,h,"markers")||b.af(i,h,"meta")||b.af(i,h,"metadata")||b.af(i,h,"fitz")}else r=!0
if(r)b.by()
else throw A.b(B.c)}}}}}b.p()
r=b.d
if(r>=a0)throw A.b(B.c)
if(!(r>=0&&r<s))return A.a(a1,r)
e=a1[r]
if(e===44){b.d=r+1
b.p()
continue}if(e===125){b.d=r+1
break}throw A.b(B.c)}else b.F(125)
b.p()
if(b.d!==a0)throw A.b(B.c)
if(q==null||p==null||o==null||n==null||m==null)throw A.b(B.c)
if(j<0)throw A.b(B.c)
d=n-o
if(q<=0||p<=0||m<0.001||m>1e4||d<=0||d>36e3)throw A.b(B.c)
if(l>=0)b.fd(l)
if(k>=0)b.fd(k)
c=A.eJ(b.c,B.u)
b.eO(c,q,p,o,n,m,j)
return c},
fd(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this
a.d=a0
a.F(91)
a.p()
s=a.d
r=a.b
if(s<r){q=a.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){a.d=s+1
return}for(s=a.at,q=a.a,p=q.length;;){a.F(123)
a.p()
o=a.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
o=q[o]!==125}else o=!1
n=null
m=-1
l=0
k=0
j=0
i=!1
h=!1
g=!1
if(o)for(;;){f=a.a9()
e=a.a8(f)
a.p()
a.F(58)
a.p()
o=e-f===2
d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===105){d=f+1
if(!(d<p))return A.a(q,d)
d=q[d]===100}}if(d){c=a.a9()
n=A.cL(q,c,a.a8(c))}else if(a.af(f,e,"layers")){m=a.d
a.E()}else{d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===105){d=f+1
if(!(d<p))return A.a(q,d)
d=q[d]===112}}if(d){l=a.X()
i=!0}else{d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===111){d=f+1
if(!(d<p))return A.a(q,d)
d=q[d]===112}}if(d){k=a.X()
h=!0}else{d=!1
if(o){if(!(f>=0&&f<p))return A.a(q,f)
if(q[f]===102){o=f+1
if(!(o<p))return A.a(q,o)
o=q[o]===114}else o=d}else o=d
if(o){j=a.X()
g=!0}else a.E()}}}a.p()
o=a.d
if(!(o>=0&&o<p))return A.a(q,o)
b=q[o]
if(b===44){a.d=o+1
a.p()
continue}if(b===125){a.d=o+1
break}throw A.b(B.c)}else a.F(125)
if(n==null)throw A.b(B.c)
s.j(0,n,new A.hg(m,l,k,j,i,h,g))
a.p()
o=a.d
if(!(o>=0&&o<p))return A.a(q,o)
b=q[o]
if(b===44){a.d=o+1
a.p()
continue}if(b===93){a.d=o+1
return}throw A.b(B.c)}},
eO(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.ch
f.ch=a
a.c=b
a.d=c
a.e=d
a.f=a0
a.r=a1
s=t.S
r=t.C
q=A.B(s,r)
p=A.B(r,s)
f.d=a2
f.F(91)
f.p()
s=f.d
if(s<f.b){r=f.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==93}else s=!1
if(s)for(s=f.a,r=s.length,o=0;;){f.aq(1)
f.im(f.d,o,q,p);++o
f.p()
n=f.d
if(!(n>=0&&n<r))return A.a(s,n)
m=s[n]
if(m===44){f.d=n+1
f.p()
continue}if(m===93){f.d=n+1
break}throw A.b(B.c)}else f.F(93)
l=a.x
for(k=0;s=l.length,k<s;++k){j=l[k]
if(j.y!==0){if(k===0)throw A.b(B.c)
r=k-1
if(!(r>=0))return A.a(l,r)
i=l[r]
if(i.y!==0)throw A.b(B.c)
j.ay=i
i.ch=!0
f.aq(4)}}if(p.a!==0){for(s=new A.aR(p,p.$ti.i("aR<1,2>")).gG(0);s.u();){h=s.d
g=q.h(0,h.b)
if(g==null)throw A.b(B.c)
h.a.db=g
if(++g.CW===2)a.ax=!0}if(a.fc())throw A.b(B.c)}a.fE()
a.dg()
f.ch=e},
im(c3,c4,c5,c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1=this,c2=null
t.E.a(c5)
t.ac.a(c6)
c1.d=c3
c1.F(123)
c1.p()
s=c1.ch
r=s.e
r===$&&A.J()
s=s.f
s===$&&A.J()
q=c1.d
if(q<c1.b){p=c1.a
if(!(q>=0&&q<p.length))return A.a(p,q)
q=p[q]!==125}else q=!1
o=c2
n=c2
m=c2
l=0
k=0
j=!1
i=0
h=1
g=c2
f=c2
e=c2
d=-1
c=-1
b=-1
if(q)for(q=c1.a,p=q.length,a=s,a0=r;;){a1=c1.a9()
a2=c1.a8(a1)
c1.p()
c1.F(58)
c1.p()
s=a2-a1
r=s===2
a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===121}}if(a3)o=c1.am()
else if(c1.aY(a1,a2,105,110,100))n=c1.am()
else if(c1.af(a1,a2,"parent"))m=c1.am()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===107){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===115}}if(a3){d=c1.d
c1.E()}else if(c1.af(a1,a2,"shapes")){c=c1.d
c1.E()}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===105){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===112}}if(a3)a0=c1.X()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===111){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===112}}if(a3)a=c1.X()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===116}}if(a3)i=c1.X()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===114}}if(a3)h=c1.X()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===98){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===109}}if(a3){l=c1.am()
if(l<0||l>16)throw A.b(B.c)}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===116}}if(a3){k=c1.am()
if(k<0||k>4)throw A.b(B.c)}else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===104){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===100}}if(a3)j=c1.bv()
else{a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===109}}if(a3){if(!c1.au()){b=c1.d
c1.E()}}else{s=s===1
if(s){if(!(a1>=0&&a1<p))return A.a(q,a1)
a3=q[a1]===119}else a3=!1
if(a3)g=c1.X()
else{if(s){if(!(a1>=0&&a1<p))return A.a(q,a1)
s=q[a1]===104}else s=!1
if(s)f=c1.X()
else if(c1.af(a1,a2,"refId")){a4=c1.a9()
e=A.cL(q,a4,c1.a8(a4))}else{if(!c1.aY(a1,a2,100,100,100)){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===97){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===111}}}else s=!0
if(s)c1.f1()
else if(c1.af(a1,a2,"hasMask")){s=c1.d
if(!(s>=0&&s<p))return A.a(q,s)
if(q[s]===116)throw A.b(B.c)
c1.E()}else{s=!0
if(!c1.af(a1,a2,"masksProperties")){a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===101){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===102}}if(!a3){a3=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===115){a3=a1+1
if(!(a3<p))return A.a(q,a3)
a3=q[a3]===121}}if(!a3)if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===112}else s=!1}else s=!1}}if(s)c1.f0()
else{s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===110){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===109}}a3=!0
if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===116){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===100}}if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===99){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===108}}if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===108){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===110}}if(!s){s=!1
if(r){if(!(a1>=0&&a1<p))return A.a(q,a1)
if(q[a1]===99){s=a1+1
if(!(s<p))return A.a(q,s)
s=q[s]===116}}s=s||c1.aY(a1,a2,104,105,120)}else s=a3}else s=a3}else s=a3}else s=a3
if(s)c1.E()
else throw A.b(B.c)}}}}}}}}}}}}}}c1.p()
s=c1.d
if(!(s>=0&&s<p))return A.a(q,s)
a5=q[s]
if(a5===44){c1.d=s+1
c1.p()
continue}if(a5===125){c1.d=s+1
break}throw A.b(B.c)}else{c1.F(125)
a=s
a0=r}a6=c1.d
if(h<=0)throw A.b(B.c)
s=o===0
if(!s&&o!==3&&o!==4)throw A.b(B.c)
a7=d>=0?c1.eR(d):$.bA()
a8=c2
if(o===4){if(c<0)throw A.b(B.c)
a9=c1.eQ(c,0)}else{if(s){if(e==null)throw A.b(B.c)
b0=c1.at.h(0,e)
if(b0==null||b0.a<0)throw A.b(B.c)
s=c1.ay
if(s.ah(0,e))throw A.b(B.c)
if(g==null){r=c1.ch.c
r===$&&A.J()
b1=r}else b1=g
if(f==null){r=c1.ch.d
r===$&&A.J()
b2=r}else b2=f
b3=b0.e?b0.b:0
if(b0.f)b4=b0.c
else{r=c1.ch
q=r.f
q===$&&A.J()
r=r.e
r===$&&A.J()
b4=b3+(q-r)}if(b4>b3)b5=b4
else{r=c1.ch
q=r.f
q===$&&A.J()
r=r.e
r===$&&A.J()
b5=b3+(q-r)}if(b0.r)b6=b0.d
else{r=c1.ch.r
r===$&&A.J()
b6=r}if(b6<0.001||b6>1e4)throw A.b(B.c)
b7=new A.dz([e,b1,b2,b3,b5])
r=c1.ax
b8=r.h(0,b7)
if(b8==null){s.k(0,e)
b8=A.eJ(c1.c,B.u)
q=c1.ch.r
q===$&&A.J()
c1.eO(b8,b1,b2,b3,b5,q,b0.a)
s.H(0,e)
r.j(0,b7,b8)
r=c1.ch
r.y=r.y+b8.y
a8=b8}else{c1.aq(b8.y)
a8=new A.cS(c2,c2,c2,new A.Z(t.g)).bK(b8)}s=c1.ch
s.z=B.I.cX(s.z,a8.z)}a9=c2}b9=A.qe(a7,a9,a0,a,j,l,a8,c2,c2,c2,k,i,h,b>=0?c1.W(b,1):c2,!1)
B.a.k(c1.ch.x,b9)
c0=n==null?c4:n
if(c5.a5(c0))throw A.b(B.c)
c5.j(0,c0,b9)
if(m!=null)c6.j(0,b9,m)
c1.d=a6},
eR(b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=this,b1=null
b0.d=b2
b0.F(123)
b0.p()
s=b0.d
if(s<b0.b){r=b0.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=-1
p=-1
o=-1
n=-1
m=-1
l=-1
k=-1
if(s)for(s=b0.a,r=s.length;;){j=b0.a9()
i=b0.a8(j)
b0.p()
b0.F(58)
b0.p()
h=i-j
g=h===1
if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===97}else f=!1
if(f){q=b0.d
b0.E()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===112}else f=!1
if(f){p=b0.d
b0.E()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===115}else f=!1
if(f){o=b0.d
b0.E()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
f=s[j]===114}else f=!1
if(f){n=b0.d
b0.E()}else{if(g){if(!(j>=0&&j<r))return A.a(s,j)
g=s[j]===111}else g=!1
if(g){m=b0.d
b0.E()}else{h=h===2
g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===115){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===107}}if(g){l=b0.d
b0.E()}else{g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===115){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===97}}if(g){k=b0.d
b0.E()}else{g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===116){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===121}}f=!0
if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===110){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===109}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===109){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===110}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===105){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===120}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===104){g=j+1
if(!(g<r))return A.a(s,g)
g=s[g]===100}}if(!g){g=!1
if(h){if(!(j>=0&&j<r))return A.a(s,j)
if(s[j]===98){h=j+1
if(!(h<r))return A.a(s,h)
h=s[h]===109}else h=g}else h=g
h=h||b0.aY(j,i,99,105,120)}else h=f}else h=f}else h=f}else h=f}else h=f
if(h)b0.E()
else throw A.b(B.c)}}}}}}}b0.p()
h=b0.d
if(!(h>=0&&h<r))return A.a(s,h)
e=s[h]
if(e===44){b0.d=h+1
b0.p()
continue}if(e===125){b0.d=h+1
break}throw A.b(B.c)}else b0.F(125)
d=l<0?$.V():b0.W(l,1)
c=k<0?$.V():b0.W(k,1)
b=$.b1()
a=b1
a0=b1
if(p>=0){a1=b0.jS(p)
if(a1!=null){a=a1.a
a0=a1.b
a2=b}else a2=b0.bo(p,2,!0)}else a2=b
a3=q<0?b:b0.bo(q,2,!0)
a4=o<0?$.cw():b0.iu(o,2,100)
a5=n<0?$.V():b0.W(n,1)
a6=m<0?$.aP():b0.W(m,1)
s=$.V()
a7=d===s?b1:d
a8=c===s?b1:c
if(a3===b&&a2===b&&a4===$.cw()&&a5===s&&a6===$.aP()&&a==null&&a0==null&&a7==null&&a8==null)return $.bA()
a9=A.hj(a3,a2,a4,a5,a6,a,a0,a7,a8)
return b0.ch.fe(a9)},
jS(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null
g.d=a
s=g.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]!==123)return f
g.d=a+1
g.p()
q=g.d
if(q<g.b){if(!(q>=0&&q<r))return A.a(s,q)
q=s[q]!==125}else q=!1
p=!1
o=-1
n=-1
if(q)for(;;){m=g.a9()
l=g.a8(m)
g.p()
g.F(58)
g.p()
q=l-m
k=q===1
if(k){if(!(m>=0&&m<r))return A.a(s,m)
j=s[m]===115}else j=!1
if(j){q=g.d
if(!(q>=0&&q<r))return A.a(s,q)
if(s[q]===116)p=g.bv()
else return f}else{if(k){if(!(m>=0&&m<r))return A.a(s,m)
j=s[m]===120}else j=!1
if(j){o=g.d
g.E()}else{if(k){if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]===121}else k=!1
if(k){n=g.d
g.E()}else{k=!1
if(q===2){if(!(m>=0&&m<r))return A.a(s,m)
if(s[m]===105){q=m+1
if(!(q<r))return A.a(s,q)
q=s[q]===120}else q=k}else q=k
if(q)g.E()
else return f}}}g.p()
q=g.d
if(!(q>=0&&q<r))return A.a(s,q)
i=s[q]
if(i===44){g.d=q+1
g.p()
continue}if(i===125){g.d=q+1
break}throw A.b(B.c)}if(!p)return f
h=o<0?$.V():g.W(o,1)
return new A.C(h,n<0?$.V():g.W(n,1))},
eQ(a,b){var s,r,q,p,o,n,m,l,k=this
if(b>64)throw A.b(B.c)
k.d=a
k.F(91)
k.p()
s=k.cy
if(b===s.length){B.a.k(s,A.i([],t.o))
B.a.k(k.db,A.i([],t.Q))}if(!(b<s.length))return A.a(s,b)
r=s[b]
s=k.db
if(!(b<s.length))return A.a(s,b)
q=s[b]
s=k.d
if(s<k.b){p=k.a
if(!(s>=0&&s<p.length))return A.a(p,s)
s=p[s]!==93}else s=!1
o=null
if(s)for(s=k.a,p=s.length;;){k.aq(1)
o=k.ip(k.d,b,r,q)
k.p()
n=k.d
if(!(n>=0&&n<p))return A.a(s,n)
m=s[n]
if(m===44){k.d=n+1
k.p()
continue}if(m===93){k.d=n+1
break}throw A.b(B.c)}else k.F(93)
s=o==null?$.bA():o
l=new A.M(A.jz(r),A.lO(q),s)
B.a.n(r)
B.a.n(q)
if(b===0&&k.CW)A.nj(l)
return l},
eK(a,b){var s,r,q,p,o
t.lI.a(b)
if(a instanceof A.L){B.a.k(b,a)
this.aq(1)}else if(a instanceof A.M){s=t.n
r=t.j
q=t.u
p=0
for(;;){o=a.a
if(!(p<(r.b(o)?J.aa(o):1)))break
o=a.a
this.eK(r.b(o)?J.O(q.a(o),p):s.a(o),b);++p}}},
ip(f9,g0,g1,g2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7=this,f8=null
t.u.a(g1)
t.R.a(g2)
f7.d=f9
f7.F(123)
f7.p()
s=f7.d
r=f7.b
if(s<r){q=f7.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]!==125}else s=!1
p=-1
o=-1
n=!1
m=0
l=1
k=1
j=1
i=4
h=1
g=1
f=1
e=1
d=-1
c=-1
b=-1
a=-1
a0=-1
a1=-1
a2=-1
a3=-1
a4=-1
a5=-1
a6=-1
a7=-1
a8=-1
a9=-1
b0=-1
b1=-1
b2=-1
b3=-1
if(s)for(s=f7.a,q=s.length;;){b4=f7.a9()
b5=f7.a8(b4)
f7.p()
f7.F(58)
f7.p()
b6=b5-b4
b7=b6===2
b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===116){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===121}}if(b8){p=f7.a9()
o=f7.a8(p)}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===104){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===100}}if(b8)n=f7.bv()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===98){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===109}}if(b8){b9=f7.am()
if(b9<0||b9>16)throw A.b(B.c)}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===107){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===115}}if(b8){d=f7.d
f7.E()}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===116}}if(b8){c=f7.d
f7.E()}else{b6=b6===1
if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===99}else b8=!1
if(b8){b=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===111}else b8=!1
if(b8){a=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===119}else b8=!1
if(b8){a0=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===112}else b8=!1
if(b8){a1=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===115}else b8=!1
if(b8){a2=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===114}else b8=!1
if(b8){b6=f7.d
if(!(b6>=0&&b6<q))return A.a(s,b6)
if(s[b6]===123){f7.E()
a3=b6}else l=f7.am()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===101}else b8=!1
if(b8){a4=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===103}else b8=!1
if(b8){a5=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===104}else b8=!1
if(b8){a6=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===97}else b8=!1
if(b8){a7=f7.d
f7.E()}else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===100}else b8=!1
if(b8){b6=f7.d
if(!(b6>=0&&b6<q))return A.a(s,b6)
if(s[b6]===91){f7.E()
a8=b6}else m=f7.am()}else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===108){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===99}}if(b8)k=f7.am()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===108){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===106}}if(b8)j=f7.am()
else{b8=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b8=b4+1
if(!(b8<q))return A.a(s,b8)
b8=s[b8]===108}}if(b8)i=f7.X()
else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b8=s[b4]===116}else b8=!1
if(b8)h=f7.am()
else{if(b6){if(!(b4>=0&&b4<q))return A.a(s,b4)
b6=s[b4]===109}else b6=!1
if(b6)g=f7.am()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===109}}if(b6)f=f7.am()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===121}}if(b6)e=f7.am()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===112){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===116}}if(b6){a9=f7.d
f7.E()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===111){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===114}}if(b6){b0=f7.d
f7.E()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===111){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===115}}if(b6){b1=f7.d
f7.E()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===114}}if(b6){b2=f7.d
f7.E()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===115}}if(b6){b3=f7.d
f7.E()}else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===110){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===109}}b8=!0
if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===110}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===105){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===120}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===110){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===112}}if(!b6)if(!f7.aY(b4,b5,99,105,120))if(!f7.aY(b4,b5,105,110,100)){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===109){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===108}}b6=b6||f7.aY(b4,b5,115,107,0)}else b6=b8
else b6=b8
else b6=b8}else b6=b8}else b6=b8}else b6=b8
if(b6)f7.E()
else{b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===107}}if(!b6){b6=!1
if(b7){if(!(b4>=0&&b4<q))return A.a(s,b4)
if(s[b4]===115){b6=b4+1
if(!(b6<q))return A.a(s,b6)
b6=s[b6]===97}}}else b6=!0
if(b6)f7.E()
else throw A.b(B.c)}}}}}}}}}}}}}}}}}}}}}}}}}}}}}f7.p()
b6=f7.d
if(!(b6>=0&&b6<q))return A.a(s,b6)
c0=s[b6]
if(c0===44){f7.d=b6+1
f7.p()
continue}if(c0===125){f7.d=b6+1
break}throw A.b(B.c)}else f7.F(125)
c1=f7.d
if(p<0||o-p!==2)throw A.b(B.c)
s=f7.a
q=s.length
if(!(p>=0&&p<q))return A.a(s,p)
c2=s[p]
b6=p+1
if(!(b6<q))return A.a(s,b6)
c3=s[b6]
b6=c2===116
if(b6&&c3===114){f7.p()
b6=f7.d
if(b6<r){if(!(b6>=0&&b6<q))return A.a(s,b6)
s=s[b6]!==93}else s=!0
if(s)throw A.b(B.c)
c4=f7.eR(f9)
f7.d=c1
return c4}s=c2===103
if(s&&c3===114){if(c<0)throw A.b(B.c)
c5=f7.eQ(c,g0+1)
if(!n){B.a.k(g1,c5)
B.a.k(g2,c5)}f7.d=c1
return f8}r=c2===115
if(r&&c3===104){if(d<0)throw A.b(B.c)
f7.dx=null
c6=f7.it(d,0,!0)
s=f7.dx
c7=s!==!1
c8=f7.dy
f7.dy=null
c9=f7.ch.eJ(c6,c7,c8)
f7.aq(B.b.P(c6.gbJ(),6))
d0=new A.ao(c6,c7,c9,m===3)
if(!n)B.a.k(g1,f7.CW?new A.L(d0):d0)
f7.d=c1
return f8}if(!(c2===102&&c3===108))q=r&&c3===116
else q=!0
if(q){if(r)f7.ch.z=!0
if(k<1||k>3||j<1||j>3)throw A.b(B.c)
d1=b<0?$.le():f7.ir(b,3,!0)
d2=a<0?$.aP():f7.W(a,1)
d3=a0<0?$.d6():f7.W(a0,1)
d4=r&&a8>=0?f7.eP(a8):f8
if(!n){f7.aq(g1.length+2)
B.a.k(g2,A.ns(g1,d1,d2,d3,r,l===2,k,j,i,f8,d4,f8))}else f7.aq(2)
f7.d=c1
return f8}if(s)s=c3===102||c3===115
else s=!1
if(s){d5=c3===115
if(d5)f7.ch.z=!0
if(k<1||k>3||j<1||j>3)throw A.b(B.c)
if(a5<0)throw A.b(B.c)
d6=f7.il(h,a5,a2,a4,a6,a7)
d2=a<0?$.aP():f7.W(a,1)
d3=a0<0?$.d6():f7.W(a0,1)
d4=d5&&a8>=0?f7.eP(a8):f8
if(!n){f7.aq(g1.length+2)
B.a.k(g2,A.ns(g1,$.le(),d2,d3,d5,l===2,k,j,i,f8,d4,d6))}else f7.aq(2)
f7.d=c1
return f8}if(!(c2===114&&c3===99))s=c2===101&&c3===108
else s=!0
if(s){d7=c2===101
d8=a1<0?$.b1():f7.bo(a1,2,!0)
d9=a2<0?$.b1():f7.W(a2,2)
e0=d7||a3<0?$.V():f7.W(a3,1)
if(!n){f7.aq(8)
s=new A.aK(d7,m===3,d8,d9,e0)
B.a.k(g1,f7.CW?new A.L(s):s)}f7.d=c1
return f8}if(r&&c3===114){e1=e!==2
if(a9<0){s=f7.ch
r=s.dx
e2=(r==null?s.dx=A.jT():r).ea(5)}else e2=f7.W(a9,1)
d8=a1<0?$.b1():f7.bo(a1,2,!0)
e3=a3<0?$.V():f7.W(a3,1)
e4=b0<0?$.V():f7.W(b0,1)
e5=b1<0?$.V():f7.W(b1,1)
e6=e1&&b2>=0?f7.W(b2,1):f8
e7=e1&&b3>=0?f7.W(b3,1):f8
if(!n){f7.aq(12)
s=new A.bd(e1,m===3,e2,d8,e3,e4,e5,e6,e7)
B.a.k(g1,f7.CW?new A.L(s):s)}f7.d=c1
return f8}if(b6&&c3===109){if(g!==1&&g!==2)throw A.b(B.c)
e8=a2<0?$.V():f7.W(a2,1)
e9=a4<0?$.aP():f7.W(a4,1)
f0=a<0?$.V():f7.W(a,1)
if(!n&&g1.length!==0){f1=A.i([],t.lQ)
for(s=g1.length,f2=0;f2<g1.length;g1.length===s||(0,A.a9)(g1),++f2)f7.eK(g1[f2],f1)
if(f1.length!==0){s=A.i([],t.o)
for(r=f1.length,f2=0;q=f1.length,f2<q;f1.length===r||(0,A.a9)(f1),++f2)s.push(f1[f2].a)
f3=A.nv(s,e8,e9,f0,g===2)
for(f4=0;f4<q;++f4)f1[f4].a=new A.bf(f3,f4)}}f7.aq(1)
f7.d=c1
return f8}if(c2===109&&c3===109){if(f<1||f>5)throw A.b(B.c)
if(!n&&g1.length!==0){f7.aq(g1.length+1)
f5=A.i([],t.o)
for(f4=0;f4<g1.length;++f4){f6=g1[f4]
if(f6 instanceof A.M){if((f6.d&1)===0)f6.bt()
s=(f6.d&2)!==0}else s=!0
if(s)B.a.k(f5,f6)}B.a.n(g1)
s=f5.length
if(s===1){if(f!==3){if(0>=s)return A.a(f5,0)
B.a.k(g1,f5[0])}}else if(s>1){s=A.nn(f5,f)
B.a.k(g1,f7.CW?new A.L(s):s)}}else f7.aq(1)
f7.d=c1
return f8}throw A.b(B.c)},
eP(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this
c.d=a
c.F(91)
c.p()
s=c.d
r=c.b
if(s<r){q=c.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===93}else q=!1
if(q){c.d=s+1
return null}p=A.i([],t.d)
for(s=c.a,q=s.length,o=null;;){c.F(123)
c.p()
n=c.d
if(n<r){if(!(n>=0&&n<q))return A.a(s,n)
n=s[n]!==125}else n=!1
m=-1
l=-1
if(n)for(;;){k=c.a9()
j=c.a8(k)
c.p()
c.F(58)
c.p()
n=j-k
i=n===1
if(i){if(!(k>=0&&k<q))return A.a(s,k)
h=s[k]===110}else h=!1
if(h){g=c.a9()
if(c.a8(g)-g!==1)throw A.b(B.c)
if(!(g>=0&&g<q))return A.a(s,g)
m=s[g]}else{if(i){if(!(k>=0&&k<q))return A.a(s,k)
i=s[k]===118}else i=!1
if(i){l=c.d
c.E()}else{i=!1
if(n===2){if(!(k>=0&&k<q))return A.a(s,k)
if(s[k]===110){n=k+1
if(!(n<q))return A.a(s,n)
n=s[n]===109}else n=i}else n=i
if(n)c.E()
else throw A.b(B.c)}}c.p()
n=c.d
if(!(n>=0&&n<q))return A.a(s,n)
f=s[n]
if(f===44){c.d=n+1
c.p()
continue}if(f===125){c.d=n+1
break}throw A.b(B.c)}else c.F(125)
e=c.d
d=l<0?$.V():c.W(l,1)
c.d=e
if(m===111){if(o!=null)throw A.b(B.c)
o=d}else if(m===((p.length&1)===0?100:103))B.a.k(p,d)
else throw A.b(B.c)
c.p()
n=c.d
if(!(n>=0&&n<q))return A.a(s,n)
f=s[n]
if(f===44){c.d=n+1
c.p()
continue}if(f===93){c.d=n+1
break}throw A.b(B.c)}s=p.length
if(s===0)return null
if((s&1)===1)B.a.k(p,B.a.ga3(p))
return A.lL(p,o==null?$.V():o)},
il(a,b,c,d,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
if(a!==1&&a!==2)throw A.b(B.c)
e.d=b
e.F(123)
e.p()
s=e.d
if(s<e.b){r=e.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=null
p=-1
if(s)for(s=e.a,r=s.length;;){o=e.a9()
n=e.a8(o)
e.p()
e.F(58)
e.p()
m=n-o===1
if(m){if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]===112}else l=!1
if(l)q=e.am()
else{if(m){if(!(o>=0&&o<r))return A.a(s,o)
m=s[o]===107}else m=!1
if(m){p=e.d
e.E()}else throw A.b(B.c)}e.p()
m=e.d
if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]
if(k===44){e.d=m+1
e.p()
continue}if(k===125){e.d=m+1
break}throw A.b(B.c)}else e.F(125)
if(q==null||q<=0||p<0)throw A.b(B.c)
j=e.is(p,-1,q)
i=c<0?$.b1():e.bo(c,2,!0)
h=d<0?$.b1():e.bo(d,2,!0)
g=a0<0?null:e.W(a0,1)
f=a1<0?null:e.W(a1,1)
return A.lN(q,j,i,h,a===2,g,f)},
jm(a,b,c,d){var s,r,q,p,o,n=this,m=n.dx
if(m==null)m=n.dx=d
s=n.dy
if(s==null){if(d===m)return
r=c*2
s=n.dy=new Uint8Array(r)
for(q=0;q<a;++q){p=q*2
o=m?1:2
if(!(p<r))return A.a(s,p)
s[p]=o}if(b){p=a*2
o=m?1:2
if(!(p>=0&&p<r))return A.a(s,p)
s[p]=o}}r=b?1:0
r=a*2+r
p=d?1:2
s.$flags&2&&A.d(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=p},
bp(a,b,c,d,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
e.d=a
e.F(123)
e.p()
s=e.d
if(s<e.b){r=e.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=null
p=-1
o=0
n=0
if(s)for(s=e.a,r=s.length;;){m=e.a9()
l=e.a8(m)
e.p()
e.F(58)
e.p()
k=l-m
j=k===1
if(j){if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]===97}else i=!1
if(i){q=e.am()
if(q!==0&&q!==1)throw A.b(B.c)}else{if(j){if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]===107}else i=!1
if(i){if(p>=0)throw A.b(B.c)
p=e.d
if(!(p>=0&&p<r))return A.a(s,p)
if(s[p]===91){e.d=p+1
e.p()
k=e.d
if(!(k>=0&&k<r))return A.a(s,k)
if(s[k]===123)k=q===1||e.j7(k)
else k=!1
if(k){h=e.iB(p)
o=h.a
n=h.b}else{e.d=p
e.E()}}else e.E()}else{if(j){if(!(m>=0&&m<r))return A.a(s,m)
i=s[m]===120}else i=!1
if(i){k=e.d
if(!(k>=0&&k<r))return A.a(s,k)
if(s[k]===34){g=e.a9()
if(e.a8(g)!==g)throw A.b(B.c)}else if(!e.au())throw A.b(B.c)}else{i=!1
if(k===2){if(!(m>=0&&m<r))return A.a(s,m)
if(s[m]===105){k=m+1
if(!(k<r))return A.a(s,k)
k=s[k]===120}else k=i}else k=i
if(!k)if(j){if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]===108}else k=!1
else k=!0
if(k)e.E()
else throw A.b(B.c)}}}e.p()
k=e.d
if(!(k>=0&&k<r))return A.a(s,k)
f=s[k]
if(f===44){e.d=k+1
e.p()
continue}if(f===125){e.d=k+1
break}throw A.b(B.c)}else e.F(125)
if(p<0)throw A.b(B.c)
if(o===0){if(q===1)throw A.b(B.c)
return e.iq(p,b,c,d,a0,a2)}return e.ik(p,o,n,b,c,d,a0,a1,a2)},
W(a,b){return this.bp(a,b,!1,0,!1,!1,0)},
it(a,b,c){return this.bp(a,b,!1,0,c,!1,0)},
ir(a,b,c){return this.bp(a,b,c,0,!1,!1,0)},
bo(a,b,c){return this.bp(a,b,!1,0,!1,c,0)},
is(a,b,c){return this.bp(a,b,!1,c,!1,!1,0)},
iu(a,b,c){return this.bp(a,b,!1,0,!1,!1,c)},
j7(a){var s,r,q,p,o,n,m=this,l=m.d
m.d=a+1
m.p()
s=m.d
r=m.b
if(s<r){q=m.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]===125}else s=!1
if(s){m.d=l
return!1}for(s=m.a,q=s.length;m.d<r;){p=m.a9()
o=m.a8(p)
m.p()
m.F(58)
m.p()
if(o-p===1){if(!(p>=0&&p<q))return A.a(s,p)
n=s[p]===116}else n=!1
if(n){s=m.au()
m.d=l
return!s}m.E()
m.p()
n=m.d
if(n>=r)break
if(!(n>=0&&n<q))return A.a(s,n)
if(s[n]===44){m.d=n+1
m.p()
continue}break}m.d=l
return!1},
iq(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k=this,j=null
k.d=a
if(e){s=k.ce(a,j,0,-1,-1,!1,0)
r=new Float32Array(s)
B.e.v(r,0,s,k.r)
return new A.F(r,j,c?2:0)}if(d>0){s=k.cf(a,d,j,0)
r=new Float32Array(s)
B.e.v(r,0,s,k.r)
return new A.F(r,j,c?2:0)}q=k.ch
p=q.dx
if(p==null)p=q.dx=A.jT()
q=k.a
if(!(a>=0&&a<q.length))return A.a(q,a)
if(q[a]===91){o=k.bQ()
if(o<b)throw A.b(B.c)
if(b===1){q=k.r
if(0>=q.length)return A.a(q,0)
return p.bD(q[0],c)}if(b===2){if(o>2&&k.w!==f)throw A.b(B.c)
q=k.r
n=q.length
if(0>=n)return A.a(q,0)
m=q[0]
if(1>=n)return A.a(q,1)
return p.cS(m,q[1],c)}q=k.r
n=q.length
if(0>=n)return A.a(q,0)
m=q[0]
if(1>=n)return A.a(q,1)
l=q[1]
if(2>=n)return A.a(q,2)
return p.cT(m,l,q[2],c)}else{if(b!==1)throw A.b(B.c)
return p.bD(k.fH(),c)}},
bQ(){var s,r,q,p,o,n,m,l,k=this
k.F(91)
k.p()
s=k.d
if(s<k.b){r=k.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]===93}else r=!1
if(r){k.d=s+1
return 0}for(s=k.a,r=s.length,q=0;;){p=k.X()
if(Math.abs(p)>34028234663852886e22)throw A.b(B.c)
o=k.r
n=o.length
if(q>=n){m=new Float32Array(n*2)
B.e.v(m,0,q,o)
k.r=m
o=m}if(q===2)k.w=p
o.$flags&2&&A.d(o)
if(!(q<o.length))return A.a(o,q)
o[q]=p;++q
k.p()
o=k.d
if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]
if(l===44){k.d=o+1
k.p()
continue}if(l===93){k.d=o+1
return q}throw A.b(B.c)}},
ce(a,b,c,d,e,f,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
g.d=a
s=g.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]===91
if(q){g.d=a+1
g.p()}g.F(123)
g.p()
p=g.d
if(p<g.b){if(!(p>=0&&p<r))return A.a(s,p)
p=s[p]!==125}else p=!1
o=null
n=0
if(p)for(m=d;;){l=g.a9()
k=g.a8(l)
g.p()
g.F(58)
g.p()
p=k-l===1
if(p){if(!(l>=0&&l<r))return A.a(s,l)
j=s[l]===99}else j=!1
if(j)o=g.bv()
else if(p){if(!(l>=0&&l<r))return A.a(s,l)
switch(s[l]){case 118:p=0
break
case 105:p=2
break
case 111:p=4
break
default:p=A.k(B.c)}j=B.b.dA(1,p)
if((n&j)>>>0!==0)throw A.b(B.c)
n=(n|j)>>>0
i=g.jk(b,c,p,m)
if(m>=0&&i*6!==m)throw A.b(B.c)
m=i*6}else throw A.b(B.c)
g.p()
p=g.d
if(!(p>=0&&p<r))return A.a(s,p)
h=s[p]
if(h===44){g.d=p+1
g.p()
continue}if(h===125){g.d=p+1
break}throw A.b(B.c)}else{g.F(125)
m=d}if(q){g.p()
g.F(93)}if(o==null||n!==21)throw A.b(B.c)
g.jm(e,f,a0,o)
return m},
jk(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this
c.F(91)
c.p()
s=c.d
if(s<c.b){r=c.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]===93}else r=!1
if(r){c.d=s+1
return 0}s=a==null
q=s?c.r:a
p=a1>=0?B.b.P(a1,6):-1
for(r=c.a,o=r.length,n=p>=0,m=0;;){c.F(91)
c.p()
l=c.X()
if(Math.abs(l)>34028234663852886e22)A.k(B.c)
c.p()
c.F(44)
c.p()
k=c.X()
if(Math.abs(k)>34028234663852886e22)A.k(B.c)
c.p()
c.F(93)
if(n&&m>=p)throw A.b(B.c)
j=b+m*6
if(s&&j+6>q.length){i=q.length
h=i*2
for(g=j+6;h<g;)h*=2
f=new Float32Array(h)
B.e.v(f,0,i,q)
c.r=f
q=f}e=j+a0
q.$flags&2&&A.d(q)
i=q.length
if(!(e>=0&&e<i))return A.a(q,e)
q[e]=l
g=e+1
if(!(g<i))return A.a(q,g)
q[g]=k;++m
c.p()
g=c.d
if(!(g>=0&&g<o))return A.a(r,g)
d=r[g]
if(d===44){c.d=g+1
c.p()
continue}if(d===93){c.d=g+1
return m}throw A.b(B.c)}},
cf(a,b,c,d){var s,r,q=this
q.d=a
s=q.bQ()
r=b*4
if(s<r||(s-r&1)===1)throw A.b(B.c)
A.nV(q.r,0,b)
if(c!=null){r=d+s
if(r>c.length)throw A.b(B.c)
B.e.v(c,d,r,q.r)}return s},
d7(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k=this
k.d=a
s=e==null?k.r:e
r=k.a
if(!(a>=0&&a<r.length))return A.a(r,a)
if(r[a]===91){q=k.bQ()
if(q<b)throw A.b(B.c)
if(b===2&&q>2&&k.w!==c)throw A.b(B.c)
for(r=k.r,p=r.length,o=s.$flags|0,n=0;n<b;++n){m=f+n
if(!(n<p))return A.a(r,n)
l=r[n]
o&2&&A.d(s)
if(!(m>=0&&m<s.length))return A.a(s,m)
s[m]=l}return b}else{if(b!==1)throw A.b(B.c)
r=k.fH()
s.$flags&2&&A.d(s)
if(!(f>=0&&f<s.length))return A.a(s,f)
s[f]=r
return 1}},
fG(a,b){var s,r,q,p,o,n,m,l=this
l.d=a
s=l.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
if(s[a]===91){l.d=a+1
l.p()
q=l.d
if(q<l.b){if(!(q>=0&&q<r))return A.a(s,q)
q=s[q]===93}else q=!1
if(q)throw A.b(B.c)
for(p=0;;p=n){o=l.X()
if(p>=8)throw A.b(B.c)
n=p+1
b.$flags&2&&A.d(b)
if(!(p<8))return A.a(b,p)
b[p]=o
l.p()
q=l.d
if(!(q>=0&&q<r))return A.a(s,q)
m=s[q]
if(m===44){l.d=q+1
l.p()
continue}if(m===93){l.d=q+1
return n}throw A.b(B.c)}}else{s=l.X()
b.$flags&2&&A.d(b)
b[0]=s
return 1}},
f_(a){var s,r=this.ch,q=r.go,p=a*4
if(q==null||q.length<p){s=Math.max(64,p)
q=r.go=new Float32Array(s)}else B.e.aw(q,0,p,0)
return q},
iB(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
g.d=a
g.F(91)
g.p()
s=g.d
r=g.b
if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
s=q[s]===93}else s=!1
if(s)throw A.b(B.c)
for(s=g.a,q=s.length,p=0,o=0;;){++p
g.F(123)
g.p()
n=g.d
if(n<r){if(!(n>=0&&n<q))return A.a(s,n)
n=s[n]!==125}else n=!1
m=!1
l=!1
if(n)for(;;){k=g.a9()
j=g.a8(k)
g.p()
g.F(58)
g.p()
n=j-k===1
if(n){if(!(k>=0&&k<q))return A.a(s,k)
i=s[k]===101}else i=!1
if(i){if(!g.au()){g.E()
m=!0}}else{if(n){if(!(k>=0&&k<q))return A.a(s,k)
n=s[k]===104}else n=!1
if(n){if(!g.au())l=g.X()===1}else g.E()}g.p()
n=g.d
if(!(n>=0&&n<q))return A.a(s,n)
h=s[n]
if(h===44){g.d=n+1
g.p()
continue}if(h===125){g.d=n+1
break}throw A.b(B.c)}else g.F(125)
if(m)++o
g.p()
n=g.d++
if(!(n>=0&&n<q))return A.a(s,n)
h=s[n]
if(h===93){if(m&&!l)throw A.b(B.c)
break}if(h!==44)throw A.b(B.c)
g.p()}return new A.C(p,o)},
ik(i0,i1,i2,i3,i4,i5,i6,i7,i8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5=this,h6=null,h7=i0+1,h8=h5.ch,h9=h8.fr
if(h9==null||h9.length<i1){s=Math.max(16,i1)
h9=h8.fr=new Float64Array(s)}r=h8.fx
q=i1*3
if(r==null||r.length<q){s=Math.max(48,q)
r=h8.fx=new Int32Array(s)}p=A.bu()
o=A.bu()
n=A.bu()
m=A.bu()
for(h8=2*i1,s=r.$flags|0,l=i1-1,k=i5>0,j=h9.$flags|0,i=h5.b,h=h5.a,g=h.length,f=h9.length,e=i3===2,d=!e,c=i1+i2,b=h5.c.d,a=i1===1,a0=h5.Q,a1=h5.z,a2=h5.y,a3=h5.x,a4=t.S,a5=t.K,a6=i1,a7=h6,a8=!1,a9=0,b0=!1,b1=!0,b2=0,b3=0,b4=0;b4<i1;++b4){h5.d=h7
h5.p()
h5.F(123)
h5.p()
b5=h5.d
if(b5<i){if(!(b5>=0&&b5<g))return A.a(h,b5)
b5=h[b5]!==125}else b5=!1
b6=0/0
b7=-1
b8=-1
b9=-1
c0=-1
c1=-1
c2=-1
c3=!1
if(b5)for(;;){c4=h5.a9()
c5=h5.a8(c4)
h5.p()
h5.F(58)
h5.p()
b5=c5-c4
c6=b5===1
if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===116}else c7=!1
if(c7)b6=h5.X()
else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===115}else c7=!1
if(c7){if(!h5.au()){b7=h5.d
h5.E()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===101}else c7=!1
if(c7){if(!h5.au()){b8=h5.d
h5.E()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===104}else c7=!1
if(c7){if(!h5.au())c3=h5.X()===1}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===111}else c7=!1
if(c7){if(!h5.au()){b9=h5.d
h5.E()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
c7=h[c4]===105}else c7=!1
if(c7){if(!h5.au()){c0=h5.d
h5.E()}}else{b5=b5===2
c7=!1
if(b5){if(!(c4>=0&&c4<g))return A.a(h,c4)
if(h[c4]===116){c7=c4+1
if(!(c7<g))return A.a(h,c7)
c7=h[c7]===111}}if(c7){if(!h5.au()){c1=h5.d
h5.E()}}else{c7=!1
if(b5){if(!(c4>=0&&c4<g))return A.a(h,c4)
if(h[c4]===116){b5=c4+1
if(!(b5<g))return A.a(h,b5)
b5=h[b5]===105}else b5=c7}else b5=c7
if(b5){if(!h5.au()){c2=h5.d
h5.E()}}else{if(c6){if(!(c4>=0&&c4<g))return A.a(h,c4)
b5=h[c4]===110}else b5=!1
if(b5)h5.E()
else throw A.b(B.c)}}}}}}}}h5.p()
b5=h5.d
if(!(b5>=0&&b5<g))return A.a(h,b5)
c8=h[b5]
if(c8===44){h5.d=b5+1
h5.p()
continue}if(c8===125){h5.d=b5+1
break}throw A.b(B.c)}if(isNaN(b6))throw A.b(B.c)
h5.p()
h7=h5.d+1
b5=b4===0
if(!b5){c6=b4-1
if(!(c6>=0&&c6<f))return A.a(h9,c6)
c6=b6<=h9[c6]}else c6=!1
if(c6)throw A.b(B.c)
j&2&&A.d(h9)
if(!(b4<f))return A.a(h9,b4)
h9[b4]=b6
if(c1<0!==c2<0)throw A.b(B.c)
c6=c1>=0
if(c6){h5.d=c1
c9=h5.bQ()
if(c9<2)throw A.b(B.c)
if(d)for(c7=h5.r,d0=c7.length,d1=0;d1<c9;++d1){if(!(d1<d0))return A.a(c7,d1)
if(c7[d1]!==0)throw A.b(B.c)}c7=h5.r
d0=c7.length
if(0>=d0)return A.a(c7,0)
d2=c7[0]
if(1>=d0)return A.a(c7,1)
d3=c7[1]
if(d2!==0||d3!==0){if(a7==null){a7=h5.f_(i1)
d4=a7}else d4=a7
c7=b4*4
d4.$flags&2&&A.d(d4)
d0=d4.length
if(!(c7<d0))return A.a(d4,c7)
d4[c7]=d2;++c7
if(!(c7<d0))return A.a(d4,c7)
d4[c7]=d3
a8=!0}}if(c2>=0){h5.d=c2
c9=h5.bQ()
if(c9<2)throw A.b(B.c)
if(d)for(c7=h5.r,d0=c7.length,d1=0;d1<c9;++d1){if(!(d1<d0))return A.a(c7,d1)
if(c7[d1]!==0)throw A.b(B.c)}c7=h5.r
d0=c7.length
if(0>=d0)return A.a(c7,0)
d2=c7[0]
if(1>=d0)return A.a(c7,1)
d3=c7[1]
if(d2!==0||d3!==0){if(a7==null){a7=h5.f_(i1)
d4=a7}else d4=a7
c7=b4*4
d0=c7+2
d4.$flags&2&&A.d(d4)
d5=d4.length
if(!(d0<d5))return A.a(d4,d0)
d4[d0]=d2
c7+=3
if(!(c7<d5))return A.a(d4,c7)
d4[c7]=d3
a8=!0}}if(b5){if(b7<0)throw A.b(B.c)
if(i6){b5=h5.ce(b7,h6,0,-1,0,!1,i1)
o.b=b5}else if(k){b5=h5.cf(b7,i5,h6,0)
o.b=b5}else{b5=h5.d7(b7,i3,i8,i4,h6,0)
o.b=b5}if(a){d6=new Float32Array(b5)
B.e.v(d6,0,b5,h5.r)
return new A.F(d6,h6,i4?2:0)}if(b)c7=b5>=32
else c7=!1
if(c7)b5=(b5+3&4294967292)>>>0
n.b=b5
b5=c*b5
m.b=b5
c7=h5.ch
b5=c7.fP(b5)
p.b=b5
c7=o.b
if(c7===o)A.k(A.v(""))
B.e.v(b5,0,c7,h5.r)
b5=n.b
if(b5===n)A.k(A.v(""))
c7=o.b
if(c7===o)A.k(A.v(""))
if(typeof b5!=="number")return b5.ai()
if(typeof c7!=="number")return A.P(c7)
if(b5>c7){d0=p.b
if(d0===p)A.k(A.v(""))
J.dO(d0,c7,b5,0)}}else{b5=n.b
if(b5===n)A.k(A.v(""))
if(typeof b5!=="number")return A.P(b5)
d7=b4*b5
if(b7<0){b5=p.b
if(b5===p)A.k(A.v(""))
c7=o.b
if(c7===o)A.k(A.v(""))
if(typeof c7!=="number")return A.P(c7)
J.lg(b5,d7,d7+c7,b5,a9)}else if(i6){b5=p.b
if(b5===p)A.k(A.v(""))
c7=o.b
if(c7===o)A.k(A.v(""))
h5.ce(b7,b5,d7,c7,b4,!1,i1)}else if(k){b5=p.b
if(b5===p)A.k(A.v(""))
d8=h5.cf(b7,i5,b5,d7)
b5=o.b
if(b5===o)A.k(A.v(""))
if(d8!==b5)throw A.b(B.c)}else{b5=p.b
if(b5===p)A.k(A.v(""))
h5.d7(b7,i3,i8,i4,b5,d7)}b5=n.b
if(b5===n)A.k(A.v(""))
c7=o.b
if(c7===o)A.k(A.v(""))
if(typeof b5!=="number")return b5.ai()
if(typeof c7!=="number")return A.P(c7)
if(b5>c7){d0=p.b
if(d0===p)A.k(A.v(""))
J.dO(d0,d7+c7,d7+b5,0)}}d9=(c3?1:0)|8
if(c6)d9|=4
b5=n.b
if(b5===n)A.k(A.v(""))
if(typeof b5!=="number")return A.P(b5)
a9=b4*b5
if(b8>=0){e0=a6+1
d7=a6*b5
if(i6){b5=p.b
if(b5===p)A.k(A.v(""))
c6=o.b
if(c6===o)A.k(A.v(""))
h5.ce(b8,b5,d7,c6,b4,!0,i1)}else if(k){b5=p.b
if(b5===p)A.k(A.v(""))
d8=h5.cf(b8,i5,b5,d7)
b5=o.b
if(b5===o)A.k(A.v(""))
if(d8!==b5)throw A.b(B.c)}else{b5=p.b
if(b5===p)A.k(A.v(""))
h5.d7(b8,i3,i8,i4,b5,d7)}b5=n.b
if(b5===n)A.k(A.v(""))
c6=o.b
if(c6===o)A.k(A.v(""))
if(typeof b5!=="number")return b5.ai()
if(typeof c6!=="number")return A.P(c6)
if(b5>c6){c7=p.b
if(c7===p)A.k(A.v(""))
J.dO(c7,d7+c6,d7+b5,0)}B.f.j(r,i1+b4,d7)
d9=(d9|2)>>>0
a9=d7
a6=e0}else{c6=Math.min(b4+1,l)
B.f.j(r,i1+b4,c6*b5)}b5=h8+b4
s&2&&A.d(r)
c6=r.length
if(!(b5<c6))return A.a(r,b5)
r[b5]=0
if(!c3&&b9>=0&&c0>=0){e1=h5.fq(b9,a3,a2)
e2=h5.fr
e3=h5.fq(c0,a1,a0)
e4=h5.fr
e5=Math.max(Math.max(e1,e2),Math.max(e3,e4))
c7=!1
if(e5!==1){d0=o.b
if(d0===o)A.k(A.v(""))
if(e5!==d0)c7=!(e&&e5===3)}if(c7)throw A.b(B.c)
c7=e1===1
d0=!0
if(!(!c7&&e1!==e5))if(!(e2!==1&&e2!==e5))if(!(e3!==1&&e3!==e5))d0=e4!==1&&e4!==e5
if(d0)throw A.b(B.c)
if(i7){d0=o.b
if(d0===o)A.k(A.v(""))}else{d0=o.b
if(d0===o)A.k(A.v(""))
d0=Math.min(A.kz(d0),1)}c9=Math.min(A.kz(d0),e5)
d0=h5.as
d5=c9*4
if(d0.length<d5){d0=Math.max(8,d5)
d0=new Float64Array(d0)
h5.as=d0}for(d5=e4===1,e6=e3===1,e7=e2===1,e8=0;e8<c9;++e8){d0=c7?0:e8
if(!(d0<8))return A.a(a3,d0)
e9=B.d.L(a3[d0],0,1)
d0=e7?0:e8
if(!(d0<8))return A.a(a2,d0)
f0=a2[d0]
d0=e6?0:e8
if(!(d0<8))return A.a(a1,d0)
f1=B.d.L(a1[d0],0,1)
d0=d5?0:e8
if(!(d0<8))return A.a(a0,d0)
f2=a0[d0]
f3=e8*4
d0=h5.as
d0.$flags&2&&A.d(d0)
f4=d0.length
if(!(f3<f4))return A.a(d0,f3)
d0[f3]=e9
f5=f3+1
if(!(f5<f4))return A.a(d0,f5)
d0[f5]=f0
f5=f3+2
if(!(f5<f4))return A.a(d0,f5)
d0[f5]=f1
f5=f3+3
if(!(f5<f4))return A.a(d0,f5)
d0[f5]=f2
if(e9!==f0||f1!==f2)d9=(d9&4294967287)>>>0}if((d9&8)===0){if(c9>1){c7=d0.length
e8=1
for(;;){if(!(e8<c9)){f6=!0
break}f3=e8*4
if(!(f3<c7))return A.a(d0,f3)
d5=d0[f3]
if(0>=c7)return A.a(d0,0)
e6=!0
if(d5===d0[0]){d5=f3+1
if(!(d5<c7))return A.a(d0,d5)
d5=d0[d5]
if(1>=c7)return A.a(d0,1)
if(d5===d0[1]){d5=f3+2
if(!(d5<c7))return A.a(d0,d5)
d5=d0[d5]
if(2>=c7)return A.a(d0,2)
if(d5===d0[2]){d5=f3+3
if(!(d5<c7))return A.a(d0,d5)
d5=d0[d5]
if(3>=c7)return A.a(d0,3)
d5=d5!==d0[3]}else d5=e6}else d5=e6}else d5=e6
if(d5){f6=!1
break}++e8}if(f6)c9=1}for(c7=h5.as,d0=c7.length,e8=0;e8<c9;++e8){d5=e8*4
e6=d5+1
if(!(e6<d0))return A.a(c7,e6)
f0=c7[e6]
d5+=3
if(!(d5<d0))return A.a(c7,d5)
f2=c7[d5]
if(!isFinite(f0)||Math.abs(f0)>1e15||!isFinite(f2)||Math.abs(f2)>1e15)b1=!1}c7=h5.ch
f7=c7.cy
if(f7==null){d0=new Float64Array(64)
f7=c7.cy=new A.h2(new A.dT(d0),A.B(a4,a5),new DataView(new ArrayBuffer(8)))}c7=h5.as
if(c9===1){d0=c7.length
if(0>=d0)return A.a(c7,0)
d5=c7[0]
if(1>=d0)return A.a(c7,1)
e6=c7[1]
if(2>=d0)return A.a(c7,2)
e7=c7[2]
if(3>=d0)return A.a(c7,3)
f8=f7.hD(d5,e6,e7,c7[3])}else f8=f7.hb(c7,c9*4)
r[b5]=f8
d9=(d9|c9<<4)>>>0
if(c9>b2)b2=c9
if(f8>b3)b3=f8
b0=!0}}if(!(b4<c6))return A.a(r,b4)
r[b4]=d9}if(!a8){f9=h5.dy==null
for(k=r.length,g0=!1,b4=0;b4<i1;++b4){if(!(b4<k))return A.a(r,b4)
j=r[b4]
s&2&&A.d(r)
r[b4]=(j&4294967291)>>>0
if(b4<l&&(r[b4]&1)===0){g1=!1
if(f9){j=n.b
if(j===n)A.k(A.v(""))
if(typeof j!=="number")return A.P(j)
g2=b4*j
j=i1+b4
if(!(j<k))return A.a(r,j)
g3=r[j]
g4=0
for(;;){j=o.b
if(j===o)A.k(A.v(""))
if(typeof j!=="number")return A.P(j)
if(!(g4<j)){g1=!0
break}j=p.b
if(j===p)A.k(A.v(""))
j=J.O(j,g2+g4)
i=p.b
if(i===p)A.k(A.v(""))
if(j!==J.O(i,g3+g4))break;++g4}}if(g1)r[b4]=(r[b4]|1)>>>0
else g0=!0}}if(!g0){for(b4=0;b4<i1;++b4){if(!(b4<k))return A.a(r,b4)
l=r[b4]
s&2&&A.d(r)
r[b4]=l&15
l=h8+b4
if(!(l<k))return A.a(r,l)
r[l]=0}b0=!1
b1=!0
b2=0
b3=0}a7=h6}g5=i2===0&&b2<16&&B.b.K(b3,2)<8388608
if(g5){for(l=r.length,b4=0;b4<i1;++b4){if(!(b4<l))return A.a(r,b4)
k=r[b4]
j=h8+b4
if(!(j<l))return A.a(r,j)
j=B.b.K(r[j],2)
s&2&&A.d(r)
r[b4]=(k&255|j<<8)>>>0}g6=i1}else g6=q
g7=b0?h5.ch.cy.a:$.hv()
h8=h5.ch
g8=h8.db
if(g8==null)g8=h8.db=A.nl(g7)
g9=g8.hd(h9,i1)
h8=m.a0()
if(typeof h8!=="number")return h8.b2()
h0=h8>=512
if(h0)h1=0
else{h8=p.a0()
s=m.a0()
if(b){l=o.a0()
if(typeof l!=="number")return l.b2()
l=l>=32}else l=!1
h1=g8.he(h8,s,l)}h2=g8.ha(r,g6)
h3=a7!=null?g8.hc(a7,i1*4):-1
h4=A.lt(p.a0(),0,m.a0())
h8=h0?g8.hI(p.a0()):g8.a
s=o.a0()
s=A.hO(h8,g5,i1,b1,h2,b,n.a0(),h3,g9,m.a0(),h1,h4,s)
h8=b?1:0
return new A.F(h6,s,h8|(i4?2:0))},
fq(a,b,c){var s,r,q,p,o,n,m,l,k,j=this
j.d=a
j.F(123)
j.p()
s=j.d
if(s<j.b){r=j.a
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s]!==125}else s=!1
q=-1
p=-1
if(s)for(s=j.a,r=s.length;;){o=j.a9()
n=j.a8(o)
j.p()
j.F(58)
j.p()
m=n-o===1
if(m){if(!(o>=0&&o<r))return A.a(s,o)
l=s[o]===120}else l=!1
if(l)q=j.fG(j.d,b)
else{if(m){if(!(o>=0&&o<r))return A.a(s,o)
m=s[o]===121}else m=!1
if(m)p=j.fG(j.d,c)
else throw A.b(B.c)}j.p()
m=j.d
if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]
if(k===44){j.d=m+1
j.p()
continue}if(k===125){j.d=m+1
break}throw A.b(B.c)}if(q<=0||p<=0)throw A.b(B.c)
j.fr=p
return q}}
A.aE.prototype={
gl(a){return this.c}}
A.cc.prototype={}
A.b5.prototype={}
A.ca.prototype={}
A.cb.prototype={}
A.jH.prototype={
fh(a){var s=this.at,r=a===0?0:a
s.$flags&2&&A.d(s,13)
s.setFloat64(0,r,!0)
return(s.getUint32(0,!0)*2654435761^s.getUint32(4,!0))>>>0},
j1(a,b){var s,r,q,p,o,n
if(typeof a=="number"&&typeof b=="number"){s=(this.fh(a)*16777619^this.fh(b))>>>0
r=this.as
q=r.h(0,s)
if(q instanceof A.b5){if(J.n(q.a,a)&&J.n(q.b,b))return q
p=new A.b5(a,b)
r.j(0,s,A.i([q,p],t.b3))
return p}else if(t.c_.b(q)){for(o=0;o<q.length;++o){n=q[o]
if(J.n(n.a,a)&&J.n(n.b,b))return n}p=new A.b5(a,b)
B.a.k(q,p)
return p}p=new A.b5(a,b)
r.j(0,s,p)
return p}return new A.b5(a,b)},
D(){var s,r,q=this,p=q.a,o=q.b,n=q.d
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r!==32&&r!==9&&r!==10&&r!==13)break;++n}q.d=n},
aT(a){var s,r,q=this,p=null,o=q.d
if(o>=q.b)throw A.b(A.r("Unexpected end of JSON at "+o,p,p))
s=q.a
if(!(o>=0&&o<s.length))return A.a(s,o)
r=s[o]
if(r===123)return q.jd(a)
if(r===91)return q.j9(a)
if(r===34){if(q.c&&a==="nm"){q.dC()
return""}if(a==="ty"||a==="mode")return q.fA(!0,!0)
return q.aZ(!1)}if(r===116){q.fB()
return!0}if(r===102){q.ft()
return!1}if(r===110)return q.fv()
if(r>=48&&r<=57||r===45)return q.fw()
throw A.b(A.r("Unexpected byte "+r+" at "+o,p,p))},
b5(){var s,r,q,p,o,n=this,m=null,l="JSON nesting depth exceeds 256 at ",k=n.d,j=n.b
if(k>=j)throw A.b(A.r("Unexpected end of JSON at "+k,m,m))
s=n.a
r=s.length
if(!(k>=0&&k<r))return A.a(s,k)
q=s[k]
if(q===34){n.dC()
return}if(q>=48&&q<=57||q===45){n.fw()
return}if(q===116){n.fB()
return}if(q===102){n.ft()
return}if(q===110){n.fv()
return}if(q===91){if(++n.e>256)throw A.b(A.r(l+k,m,m))
n.d=k+1
n.D()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===93}else p=!1
if(p){n.d=k+1;--n.e
return}for(;;){n.b5()
n.D()
k=n.d
if(k>=j)throw A.b(A.r("Unterminated array at "+k,m,m))
if(!(k>=0&&k<r))return A.a(s,k)
o=s[k]
if(o===44){n.d=k+1
n.D()
continue}if(o===93){n.d=k+1;--n.e
return}throw A.b(A.r('Expected "," or "]" at '+k,m,m))}}if(q===123){if(++n.e>256)throw A.b(A.r(l+n.d,m,m));++n.d
n.D()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]===125}else p=!1
if(p){n.d=k+1;--n.e
return}for(;;){k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]!==34}else p=!0
if(p)throw A.b(A.r("Expected object key at "+k,m,m))
n.dC()
n.D()
k=n.d
if(k<j){if(!(k>=0&&k<r))return A.a(s,k)
p=s[k]!==58}else p=!0
if(p)throw A.b(A.r('Expected ":" at '+k,m,m))
n.d=k+1
n.D()
n.b5()
n.D()
k=n.d
if(k>=j)throw A.b(A.r("Unterminated object at "+k,m,m))
if(!(k>=0&&k<r))return A.a(s,k)
o=s[k]
if(o===44){n.d=k+1
n.D()
continue}if(o===125){n.d=k+1;--n.e
return}throw A.b(A.r('Expected "," or "}" at '+k,m,m))}}throw A.b(A.r("Unexpected byte "+q+" at "+n.d,m,m))},
bs(a){var s,r,q,p,o,n,m,l,k=this,j=null
t.P.a(a)
for(s=k.c,r=k.b,q=k.a,p=q.length;;){o=k.d
if(o>=r)throw A.b(A.r("Unterminated object at "+o,j,j))
if(!(o>=0&&o<p))return A.a(q,o)
n=q[o]
if(n===125){k.d=o+1;--k.e
return a}if(n!==44)throw A.b(A.r('Expected "," or "}" at '+o,j,j))
k.d=o+1
k.D()
o=k.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
m=q[o]!==34}else m=!0
if(m)throw A.b(A.r("Expected object key at "+o,j,j))
l=k.aZ(!0)
k.D()
o=k.d
if(o<r){if(!(o>=0&&o<p))return A.a(q,o)
m=q[o]!==58}else m=!0
if(m)throw A.b(A.r('Expected ":" at '+o,j,j))
k.d=o+1
k.D()
if(s)o=l==="nm"||l==="ix"||l==="np"||l==="cix"
else o=!1
if(o)k.b5()
else a.j(0,l,k.aT(l))
k.D()}},
jb(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=null
for(s=f.a,r=s.length,q=f.b,p=e,o=p,n=!1,m=!1;;){l=f.d
if(l<q){if(!(l>=0&&l<r))return A.a(s,l)
k=s[l]!==34}else k=!0
if(k)throw A.b(A.r("Expected object key at "+l,e,e))
j=f.aZ(!0)
f.D()
l=f.d
if(l<q){if(!(l>=0&&l<r))return A.a(s,l)
k=s[l]!==58}else k=!0
if(k)throw A.b(A.r('Expected ":" at '+l,e,e))
f.d=l+1
f.D()
l=j==="x"
i=f.aT(l||j==="y"?"_easeXY":j)
f.D()
if(l){o=i
n=!0}else{if(j!=="y"){h=A.B(t.N,t.z)
if(n)h.j(0,"x",o)
if(m)h.j(0,"y",p)
h.j(0,j,i)
return f.bs(h)}p=i
m=!0}l=f.d
if(l>=q)throw A.b(A.r("Unterminated object at "+l,e,e))
if(!(l>=0&&l<r))return A.a(s,l)
g=s[l]
if(g===44){f.d=l+1
f.D()
continue}if(g===125){f.d=l+1;--f.e
return f.j1(o,p)}throw A.b(A.r('Expected "," or "}" at '+l,e,e))}},
fp(b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=this,b6=null,b7="Unterminated object at ",b8='Expected "," or "}" at '
for(s=b5.a,r=s.length,q=b5.b,p=b9,o=b6,n=o,m=n,l=m,k=l,j=k,i=j,h=0,g=0,f=0,e=-1,d=-1,c=-1,b=!1,a=!1,a0=!1,a1=!1;;){if(p!=null){a2=p
p=b6}else{a3=b5.d
if(a3<q){if(!(a3>=0&&a3<r))return A.a(s,a3)
a4=s[a3]!==34}else a4=!0
if(a4)throw A.b(A.r("Expected object key at "+a3,b6,b6))
a2=b5.aZ(!0)}b5.D()
a3=b5.d
if(a3<q){if(!(a3>=0&&a3<r))return A.a(s,a3)
a4=s[a3]!==58}else a4=!0
if(a4)throw A.b(A.r('Expected ":" at '+a3,b6,b6))
b5.d=a3+1
b5.D()
a3=a2==="v"
a4=!1
if(a3||a2==="i"||a2==="o"){a5=b5.d
if(a5<q){if(!(a5>=0&&a5<r))return A.a(s,a5)
a4=s[a5]===91}}a6=!0
a7=!0
a8=!0
if(a4){a9=b5.d
if(++b5.e>256)throw A.b(A.r("JSON nesting depth exceeds 256 at "+a9,b6,b6))
b5.d=a9+1
b5.D()
a4=b5.d
if(a4<q){if(!(a4>=0&&a4<r))return A.a(s,a4)
a4=s[a4]===91}else a4=!1
if(a4)if(b5.h1()){--b5.e
a4=b5.y
a4.toString
b0=b5.z
b1=b5.Q
if(a3){a=a6
e=b1
h=b0
m=a4}else if(a2==="i"){a0=a7
d=b1
g=b0
n=a4}else{a1=a8
c=b1
f=b0
o=a4}b5.D()
a3=b5.d
if(a3>=q)throw A.b(A.r(b7+a3,b6,b6))
if(!(a3>=0&&a3<r))return A.a(s,a3)
b2=s[a3]
if(b2===44){b5.d=a3+1
b5.D()
continue}if(b2===125){b5.d=a3+1;--b5.e
s=m!=null
if(s&&n!=null&&o!=null&&e===d&&e===c)return new A.ca(i,b6,b6,b6,m,h,n,g,o,f,e)
if(j==null)s=s?new A.aE(m,h,e):b6
else s=j
if(k==null)r=n!=null?new A.aE(n,g,d):b6
else r=k
if(l==null)q=o!=null?new A.aE(o,f,c):b6
else q=l
return new A.ca(i,s,r,q,b6,0,b6,0,b6,0,-1)}throw A.b(A.r(b8+a3,b6,b6))}--b5.e
b5.d=a9}b3=b5.aT(a2)
b5.D()
if(a2==="c"){i=b3
b=!0}else if(a3){a=a6
j=b3}else if(a2==="i"){a0=a7
k=b3}else{if(a2!=="o"){b4=A.B(t.N,t.z)
if(b)b4.j(0,"c",i)
if(a){if(j==null)s=m!=null?new A.aE(m,h,e):b6
else s=j
b4.j(0,"v",s)}if(a0){if(k==null)s=n!=null?new A.aE(n,g,d):b6
else s=k
b4.j(0,"i",s)}if(a1){if(l==null)s=o!=null?new A.aE(o,f,c):b6
else s=l
b4.j(0,"o",s)}b4.j(0,a2,b3)
return b5.bs(b4)}a1=a8
l=b3}a3=b5.d
if(a3>=q)throw A.b(A.r(b7+a3,b6,b6))
if(!(a3>=0&&a3<r))return A.a(s,a3)
b2=s[a3]
if(b2===44){b5.d=a3+1
b5.D()
continue}if(b2===125){b5.d=a3+1;--b5.e
s=m!=null
if(s&&n!=null&&o!=null&&e===d&&e===c)return new A.ca(i,b6,b6,b6,m,h,n,g,o,f,e)
if(j==null)s=s?new A.aE(m,h,e):b6
else s=j
if(k==null)r=n!=null?new A.aE(n,g,d):b6
else r=k
if(l==null)q=o!=null?new A.aE(o,f,c):b6
else q=l
return new A.ca(i,s,r,q,b6,0,b6,0,b6,0,-1)}throw A.b(A.r(b8+a3,b6,b6))}},
ja(){return this.fp(null)},
jc(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=null
for(s=a6.a,r=s.length,q=a6.b,p=a7,o=p,n=o,m=n,l=m,k=l,j=k,i=j,h=!1,g=!1,f=!1,e=!1,d=!1,c=!1,b=!1,a=!1;;){a0=a6.d
if(a0<q){if(!(a0>=0&&a0<r))return A.a(s,a0)
a1=s[a0]!==34}else a1=!0
if(a1)throw A.b(A.r("Expected object key at "+a0,a7,a7))
a2=a6.aZ(!0)
a6.D()
a0=a6.d
if(a0<q){if(!(a0>=0&&a0<r))return A.a(s,a0)
a1=s[a0]!==58}else a1=!0
if(a1)throw A.b(A.r('Expected ":" at '+a0,a7,a7))
a6.d=a0+1
a6.D()
if(a2==="n")a6.b5()
else{a0=a2==="i"
a3=a6.aT(a0||a2==="o"?"_ease":a2)
if(a2==="t"){i=a3
h=!0}else if(a2==="s"){j=a3
g=!0}else if(a2==="e"){k=a3
f=!0}else if(a2==="h"){l=a3
e=!0}else if(a0){m=a3
d=!0}else if(a2==="o"){n=a3
c=!0}else if(a2==="ti"){o=a3
b=!0}else{if(a2!=="to"){a4=A.B(t.N,t.z)
if(h)a4.j(0,"t",i)
if(g)a4.j(0,"s",j)
if(f)a4.j(0,"e",k)
if(e)a4.j(0,"h",l)
if(d)a4.j(0,"i",m)
if(c)a4.j(0,"o",n)
if(b)a4.j(0,"ti",o)
if(a)a4.j(0,"to",p)
a4.j(0,a2,a3)
a6.D()
return a6.bs(a4)}p=a3
a=!0}}a6.D()
a0=a6.d
if(a0>=q)throw A.b(A.r("Unterminated object at "+a0,a7,a7))
if(!(a0>=0&&a0<r))return A.a(s,a0)
a5=s[a0]
if(a5===44){a6.d=a0+1
a6.D()
continue}if(a5===125){a6.d=a0+1;--a6.e
return new A.cb(i,j,k,l,m,n,o,p)}throw A.b(A.r('Expected "," or "}" at '+a0,a7,a7))}},
fz(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=null
for(s=b.b,r=b.a,q=r.length,p=a0,o=a,n=o,m=n,l=m,k=!1,j=!1,i=!1,h=!1;;){b.D()
g=b.d
if(g<s){if(!(g>=0&&g<q))return A.a(r,g)
f=r[g]!==58}else f=!0
if(f)throw A.b(A.r('Expected ":" at '+g,a,a))
b.d=g+1
b.D()
if(p==="ix")b.b5()
else{e=b.aT(p)
if(p==="a"){l=e
k=!0}else if(p==="k"){m=e
j=!0}else if(p==="x"){n=e
i=!0}else{if(p!=="l"){d=A.B(t.N,t.z)
if(k)d.j(0,"a",l)
if(j)d.j(0,"k",m)
if(i)d.j(0,"x",n)
if(h)d.j(0,"l",o)
if(b.c)s=p==="nm"||p==="np"||p==="cix"
else s=!1
if(!s)d.j(0,p,e)
b.D()
return b.bs(d)}o=e
h=!0}}b.D()
g=b.d
if(g>=s)throw A.b(A.r("Unterminated object at "+g,a,a))
if(!(g>=0&&g<q))return A.a(r,g)
c=r[g]
if(c===44){b.d=g+1
b.D()
g=b.d
if(g<s){if(!(g>=0&&g<q))return A.a(r,g)
f=r[g]!==34}else f=!0
if(f)throw A.b(A.r("Expected object key at "+g,a,a))
p=b.aZ(!0)
continue}if(c===125){b.d=g+1;--b.e
if(j)return new A.cc(l,m,n)
d=A.B(t.N,t.z)
if(k)d.j(0,"a",l)
if(i)d.j(0,"x",n)
if(h)d.j(0,"l",o)
return d}throw A.b(A.r('Expected "," or "}" at '+g,a,a))}},
jd(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e="Expected object key at ",d='Expected ":" at '
if(++g.e>256)throw A.b(A.r("JSON nesting depth exceeds 256 at "+g.d,f,f));++g.d
g.D()
s=g.d
r=g.b
if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]===125}else q=!1
if(q){g.d=s+1;--g.e
return A.B(t.N,t.z)}q=g.c
if(q&&a!=="slots"){if(a==="_kf")return g.jc()
if(a==="_bez")return g.ja()
if(a==="_ease")return g.jb()
if(a==="k"){if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==34}else q=!0
if(q)throw A.b(A.r(e+s,f,f))
p=g.aZ(!0)
if(p==="a"||p==="k"||p==="ix"||p==="l")return g.fz(p)
if(p==="c"||p==="v"||p==="i"||p==="o")return g.fp(p)
g.D()
s=g.d
if(s<r){r=g.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]!==58}else r=!0
if(r)throw A.b(A.r(d+s,f,f))
g.d=s+1
g.D()
o=A.B(t.N,t.z)
if(p==="nm"||p==="np"||p==="cix")g.b5()
else o.j(0,p,g.aT(p))
g.D()
return g.bs(o)}if(a!=null){if(s<r){q=g.a
if(!(s>=0&&s<q.length))return A.a(q,s)
q=q[s]!==34}else q=!0
if(q)throw A.b(A.r(e+s,f,f))
p=g.aZ(!0)
if(p==="a"||p==="k"||p==="ix"||p==="l")return g.fz(p)
g.D()
s=g.d
if(s<r){r=g.a
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]!==58}else r=!0
if(r)throw A.b(A.r(d+s,f,f))
g.d=s+1
g.D()
o=A.B(t.N,t.z)
if(p==="nm"||p==="np"||p==="cix")g.b5()
else o.j(0,p,g.aT(p))
g.D()
return g.bs(o)}}o=A.B(t.N,t.z)
for(s=g.a,n=s.length,m=a==="slots",l=!m;;){k=g.d
if(k<r){if(!(k>=0&&k<n))return A.a(s,k)
j=s[k]!==34}else j=!0
if(j)throw A.b(A.r(e+k,f,f))
i=g.aZ(!0)
g.D()
k=g.d
if(k<r){if(!(k>=0&&k<n))return A.a(s,k)
j=s[k]!==58}else j=!0
if(j)throw A.b(A.r(d+k,f,f))
g.d=k+1
g.D()
k=!1
if(q)if(l)k=i==="nm"||i==="ix"||i==="np"||i==="cix"
if(k)g.b5()
else o.j(0,i,g.aT(m?f:i))
g.D()
k=g.d
if(k>=r)throw A.b(A.r("Unterminated object at "+k,f,f))
if(!(k>=0&&k<n))return A.a(s,k)
h=s[k]
if(h===44){g.d=k+1
g.D()
continue}if(h===125){g.d=k+1;--g.e
return o}throw A.b(A.r('Expected "," or "}" at '+k,f,f))}},
j9(a){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=null
if(++h.e>256)throw A.b(A.r("JSON nesting depth exceeds 256 at "+h.d,g,g))
s=++h.d
h.D()
r=h.d
q=h.b
p=r<q
if(p){o=h.a
if(!(r>=0&&r<o.length))return A.a(o,r)
o=o[r]===93}else o=!1
if(o){h.d=r+1;--h.e
return[]}o=!1
if(a==="v"||a==="i"||a==="o")if(p){p=h.a
if(!(r>=0&&r<p.length))return A.a(p,r)
r=p[r]===91}else r=o
else r=o
if(r){n=h.jU()
if(n!=null){--h.e
return n}h.d=s
h.D()}r=h.d
if(r<q){p=h.a
if(!(r>=0&&r<p.length))return A.a(p,r)
m=p[r]}else m=0
if(m>=48&&m<=57||m===45){r=a==="k"||a==="s"||a==="e"||a==="to"||a==="ti"
l=h.jT(r,a==="_easeXY")
if(l!=null){--h.e
return l}h.d=s
h.D()}if(a==="k")k="_kf"
else k=a==="s"||a==="e"?"_bez":g
j=[]
for(s=h.a,r=s.length;;){j.push(h.aT(k))
h.D()
p=h.d
if(p>=q)throw A.b(A.r("Unterminated array at "+p,g,g))
if(!(p>=0&&p<r))return A.a(s,p)
i=s[p]
if(i===44){h.d=p+1
h.D()
continue}if(i===93){h.d=p+1;--h.e
return j}throw A.b(A.r('Expected "," or "]" at '+p,g,g))}},
h1(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.f,d=f.a,c=f.b
for(s=d.length,r=0;;){q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==91}else p=!0
if(p)return!1
f.d=q+1
f.D()
o=f.dH()
if(o==null||Math.abs(o)>34028234663852886e22)return!1
f.D()
q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==44}else p=!0
if(p)return!1
f.d=q+1
f.D()
n=f.dH()
if(n==null||Math.abs(n)>34028234663852886e22)return!1
f.D()
q=f.d
if(q<c){if(!(q>=0&&q<s))return A.a(d,q)
p=d[q]!==93}else p=!0
if(p)return!1
f.d=q+1
m=r*2
q=e.length
if(m+2>q){l=new Float32Array(q*2)
B.e.v(l,0,m,e)
f.f=l
e=l}e.$flags&2&&A.d(e)
q=e.length
if(!(m<q))return A.a(e,m)
e[m]=o
p=m+1
if(!(p<q))return A.a(e,p)
e[p]=n;++r
f.D()
q=f.d
if(q>=c)return!1
if(!(q>=0&&q<s))return A.a(d,q)
k=d[q]
if(k===44){f.d=q+1
f.D()
continue}if(k===93){f.d=q+1
j=r*2
if(j<=2048){i=f.w
if(i==null||f.x+j>2048){i=f.w=new Float32Array(2048)
f.x=0}h=f.x
s=h+j
B.e.v(i,h,s,e)
f.x=s
f.y=i
f.z=h
f.Q=r
return!0}g=new Float32Array(j)
B.e.v(g,0,j,e)
f.y=g
f.z=0
f.Q=r
return!0}return!1}},
jU(){var s,r=this
if(!r.h1())return null
s=r.y
s.toString
return new A.aE(s,r.z,r.Q)},
jT(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.r,f=h.a,e=h.b
for(s=f.length,r=0;;r=n){q=h.dH()
if(q==null)return null
p=g.length
if(r>=p){o=new Float64Array(p*2)
B.h.v(o,0,r,g)
h.r=o
g=o}n=r+1
g.$flags&2&&A.d(g)
p=g.length
if(!(r<p))return A.a(g,r)
g[r]=q
h.D()
m=h.d
if(m>=e)return null
if(!(m>=0&&m<s))return A.a(f,m)
l=f[m]
if(l===44){h.d=m+1
h.D()
continue}if(l===93){h.d=m+1
if(b&&n===1){if(0>=p)return A.a(g,0)
return g[0]}if(a){j=0
for(;;){if(!(j<n)){k=!0
break}if(!(j<p))return A.a(g,j)
if(Math.abs(g[j])>34028234663852886e22){k=!1
break}++j}if(k){i=new Float32Array(n)
for(j=0;j<n;++j){if(!(j<p))return A.a(g,j)
s=g[j]
if(!(j<n))return A.a(i,j)
i[j]=s}return i}}i=new Float64Array(n)
B.h.v(i,0,n,g)
return i}return null}},
dH(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.a,d=g.b,c=g.d
if(c>=d)return f
s=e.length
if(!(c>=0&&c<s))return A.a(e,c)
r=e[c]===45
if(r){q=c+1
if(q>=d)return f}else q=c
if(!(q<s))return A.a(e,q)
p=e[q]
if(p<48||p>57)return f
o=0
n=0
if(p===48){++q
if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]
m=m>=48&&m<=57}else m=!1
if(m)return f}else while(q<d){if(!(q<s))return A.a(e,q)
l=e[q]-48
if(l<0||l>9)break
if(n<15)o=o*10+l;++n;++q}k=n>15
if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]===46}else m=!1
j=0
if(m){++q
for(i=q;i<d;){if(!(i<s))return A.a(e,i)
l=e[i]-48
if(l<0||l>9)break
if(n<15){o=o*10+l;++j}else k=!0;++n;++i}if(i===q)return f
q=i}if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]
m=m===101||m===69}else m=!1
if(m){++q
if(q<d){if(!(q<s))return A.a(e,q)
m=e[q]
m=m===43||m===45}else m=!1
if(m)++q
i=q
for(;;){if(i<d){if(!(i<s))return A.a(e,i)
m=e[i]
m=m>=48&&m<=57}else m=!1
if(!m)break;++i}if(i===q)return f
h=A.i5(A.cL(e,c,i))
if(h==null||!isFinite(h))return f
g.d=i
return h}if(k){h=A.i5(A.cL(e,c,q))
if(h==null||!isFinite(h))return f
g.d=q
return h}g.d=q
if(j===0)h=o
else{if(!(j<16))return A.a(B.E,j)
h=o/B.E[j]}return r?-h:h},
fw(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c="Invalid number at ",b=null,a="Non-finite JSON number at ",a0=d.a,a1=d.b,a2=d.d,a3=a0.length
if(!(a2>=0&&a2<a3))return A.a(a0,a2)
s=a0[a2]===45
if(s){r=a2+1
if(r>=a1)throw A.b(A.r(c+a2,b,b))}else r=a2
if(!(r<a3))return A.a(a0,r)
q=a0[r]
if(q<48||q>57)throw A.b(A.r(c+a2,b,b))
p=0
o=0
if(q===48){++r
if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n>=48&&n<=57}else n=!1
if(n)throw A.b(A.r("Leading zero in number at "+a2,b,b))}else while(r<a1){if(!(r<a3))return A.a(a0,r)
m=a0[r]-48
if(m<0||m>9)break
if(o<15)p=p*10+m;++o;++r}l=o>15
if(r<a1){if(!(r<a3))return A.a(a0,r)
k=a0[r]===46}else k=!1
j=0
if(k){++r
for(i=r;i<a1;){if(!(i<a3))return A.a(a0,i)
m=a0[i]-48
if(m<0||m>9)break
if(o<15){p=p*10+m;++j}else l=!0;++o;++i}if(i===r)throw A.b(A.r("Invalid fraction at "+a2,b,b))
r=i}if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n===101||n===69}else n=!1
if(n){++r
if(r<a1){if(!(r<a3))return A.a(a0,r)
n=a0[r]
n=n===43||n===45}else n=!1
if(n)++r
i=r
for(;;){if(i<a1){if(!(i<a3))return A.a(a0,i)
n=a0[i]
n=n>=48&&n<=57}else n=!1
if(!n)break;++i}if(i===r)throw A.b(A.r("Invalid exponent at "+a2,b,b))
r=i
k=!0
l=!0}d.d=r
if(!k&&!l){if(s&&p===0)return-0.0
return s?-p:p}if(l){h=A.cL(a0,a2,r)
if(k){g=A.o9(h)
if(!isFinite(g))throw A.b(A.r(a+a2,b,b))
return g}f=A.lB(h,b)
if(f!=null)return f
e=A.o9(h)
if(!isFinite(e))throw A.b(A.r(a+a2,b,b))
return e}if(j===0)g=p
else{if(!(j<16))return A.a(B.E,j)
g=p/B.E[j]}return s?-g:g},
dC(){var s,r,q,p=this,o=null,n=p.a,m=p.b,l=++p.d
for(s=n.length,r=l;r<m;){if(!(r>=0&&r<s))return A.a(n,r)
q=n[r]
if(q===34){p.d=r+1
return}if(q===92){p.fs(l-1)
return}if(q<32)throw A.b(A.r(u.f+r,o,o));++r}throw A.b(A.r("Unterminated string at "+l,o,o))},
fA(a,b){var s,r,q,p,o,n,m,l=this,k=null,j=l.a,i=l.b,h=++l.d
for(s=j.length,r=h,q=0;r<i;){if(!(r>=0&&r<s))return A.a(j,r)
p=j[r]
if(p===34){l.d=r+1
o=r-h
if(o===0)return""
n=(q&128)===0
if(a&&n){m=b?A.qg(j,h,o):A.qf(j,h,o)
if(m!=null)return m}if(n)return A.cL(j,h,r)
s=t.L.a(A.iy(j,h,r))
return new A.hl(!1).eT(s,0,k,!0)}if(p===92)return l.fs(h-1)
if(p<32)throw A.b(A.r(u.f+r,k,k))
q|=p;++r}throw A.b(A.r("Unterminated string at "+h,k,k))},
aZ(a){return this.fA(a,!1)},
fs(a){var s,r,q=null,p=this.a,o=this.b,n=a+1
for(s=p.length;n<o;){if(!(n>=0&&n<s))return A.a(p,n)
r=p[n]
if(r===92){n+=2
continue}if(r===34){s=n+1
this.d=s
s=t.L.a(A.iy(p,a,s))
return A.E(B.B.bY(new A.hl(!1).eT(s,0,q,!0),q))}++n}throw A.b(A.r("Unterminated escaped string at "+a,q,q))},
fB(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===114){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===117){m=o+3
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===101}}}if(m){p.d=n
return!0}throw A.b(A.r("Invalid token at "+o,null,null))},
ft(){var s,r,q,p=this,o=p.d,n=o+5,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===97){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===108){r=o+3
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===115){m=o+4
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===101}}}}if(m){p.d=n
return!1}throw A.b(A.r("Invalid token at "+o,null,null))},
fv(){var s,r,q,p=this,o=p.d,n=o+4,m=!1
if(n<=p.b){s=p.a
r=o+1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===117){r=o+2
if(!(r>=0&&r<q))return A.a(s,r)
if(s[r]===108){m=o+3
if(!(m>=0&&m<q))return A.a(s,m)
m=s[m]===108}}}if(m){p.d=n
return null}throw A.b(A.r("Invalid token at "+o,null,null))}}
A.fV.prototype={}
A.dY.prototype={
br(){return"FastLottieCompliance."+this.b}}
A.e_.prototype={
C(a){return this.b+" at "+this.a}}
A.c5.prototype={
M(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.c5&&A.kF(b)===A.kF(r)&&b.b.M(0,r.b)&&b.c===r.c&&b.d===r.d&&b.e===r.e
else s=!0
return s},
ga1(a){var s=this
return A.cJ(A.kF(s),null,s.b,s.c,s.d,s.e)}}
A.ar.prototype={
br(){return"LottieProperty."+this.b}}
A.c7.prototype={
br(){return"LottieOperation."+this.b}}
A.bH.prototype={
br(){return"LottieSelector."+this.b}}
A.bI.prototype={
M(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.bI&&r.a===b.a&&r.c==b.c&&A.ho(r.b,b.b)
else s=!0
return s},
ga1(a){return A.cJ(this.a,this.c,A.em(this.b),B.i,B.i,B.i)}}
A.bJ.prototype={
i7(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=null
if(this.a.c!=null&&this.b!==B.p)throw A.b(A.a0("Original color selectors only replace solid colors",j))
s=this.b
A:{if(B.C===s||B.y===s){r=2
break A}if(B.z===s){r=J.aa(c)
break A}r=1
break A}q=J.A(c)
p=!0
if(!q.gT(c))if(e.length===J.aa(f)){p=q.gl(c)
o=e.length
r=p!==r*(o===0?1:o)}else r=p
else r=p
if(r)throw A.b(A.a0("Invalid property sample count",j))
for(r=e.length,n=0;n<r;++n){p=e[n]
if(isFinite(p))p=n>0&&p<=e[n-1]
else p=!0
if(p)throw A.b(A.a0("Keyframes must increase",j))}for(r=q.gG(c),q=s!==B.p,p=s===B.t,o=s===B.F,m=s===B.z;r.u();){l=r.gB()
if(!isFinite(l)||Math.abs(l)>34e35)throw A.b(A.fj(l,"sample",j))
if(p)k=l<0||l>1
else k=!1
if(!k)k=o&&l<0
else k=!0
if(k)throw A.b(A.lD(l,s.b))
if(!q||m){A.j(l)
if(l<0||l>16777215)A.k(A.ac(l,0,16777215,"rgb",j))}}},
M(a,b){var s,r=this
if(b==null)return!1
if(r!==b)s=b instanceof A.bJ&&r.a.M(0,b.a)&&r.b===b.b&&r.c===b.c&&A.ho(r.d,b.d)&&A.ho(r.e,b.e)&&A.ho(r.f,b.f)
else s=!0
return s},
ga1(a){var s=this
return A.cJ(s.a,s.b,s.c,A.em(s.d),A.em(s.e),A.em(s.f))}}
A.dZ.prototype={
gbh(){var s=this.b
return s.length!==0&&B.a.b_(s,new A.hH())},
M(a,b){var s
if(b==null)return!1
if(this!==b)s=b instanceof A.dZ&&A.ho(this.b,b.b)
else s=!0
return s},
ga1(a){var s=this.b,r=this.a
return s.length===0?B.au.ga1(r):A.cJ(r,A.em(s),B.i,B.i,B.i,B.i)}}
A.hH.prototype={
$1(a){t.g6.a(a)
return a.a.a!==B.A||a.b!==B.p},
$S:62}
A.hG.prototype={
$1(a){return A.dD(a)},
$S:63}
A.dT.prototype={}
A.cE.prototype={}
A.hN.prototype={
jB(a){var s,r,q,p,o,n,m,l,k,j=this,i=null,h=j.z
if(h==null)return i
if(!(a<h.length))return A.a(h,a)
s=h[a]
if(s!=null)return s.b.length===0?i:s
r=j.x
q=!0
if(r>=0)if(a<j.b-1)if(!j.hE(a)){q=j.a.c
p=j.w+a
if(!(p>=0&&p<q.length))return A.a(q,p)
p=(q[p]&4)===0
q=p}if(q){B.a.j(h,a,$.mj())
return i}q=j.a
o=q.d
p=j.f
n=j.hv(a)
m=r+a*4
r=o.length
if(!(m>=0&&m<r))return A.a(o,m)
l=!0
if(o[m]===0){k=m+1
if(!(k<r))return A.a(o,k)
if(o[k]===0){k=m+2
if(!(k<r))return A.a(o,k)
if(o[k]===0){l=m+3
if(!(l<r))return A.a(o,l)
l=o[l]!==0
r=l}else r=l}else r=l}else r=l
if(r){r=q.b
q=new Float32Array(8)
q=new A.f4(q,new Float32Array(129))
q.ia(r,p+a*j.d,p+n,o,m)
B.a.j(h,a,q)
return q}B.a.j(h,a,$.mj())
return i},
gcV(){var s=this.a.a,r=this.e+this.b-1
if(!(r>=0&&r<s.length))return A.a(s,r)
return s[r]},
hE(a){var s=this.a.c,r=this.w+a
if(!(r>=0&&r<s.length))return A.a(s,r)
return(s[r]&1)!==0},
hv(a){var s,r,q,p=this
if((p.y&1)!==0){s=a+1
r=p.b
r=s<r?s:r-1
return r*p.d}r=p.a.c
q=p.w+p.b+a
if(!(q>=0&&q<r.length))return A.a(r,q)
return r[q]},
dY(a,b){var s,r
if(b<=0)return 0
if(b>=1)return 1
s=this.a.e
if(s.b===a&&s.c===b)return s.d
r=A.pi(s.a,a,b)
s.b=a
s.c=b
return s.d=r}}
A.F.prototype={
gbJ(){var s=this.a
s=s==null?null:s.length
return s==null?this.b.c:s},
ghV(){var s,r,q,p,o=this,n=o.b
if(n==null)return 0
s=o.r
r=n.a
q=r.a
p=n.e
if(!(p>=0&&p<q.length))return A.a(q,p)
if(s<q[p])return-1/0
if(s>=n.gcV())return 1/0
if(n.hE(o.f)){s=o.f
r=r.a
s=p+s
if(!(s<r.length))return A.a(r,s)
s=r[s]}else s=o.r
return s},
q(a){var s=this,r=s.a
if(r!=null)return r
if(a===s.r){r=s.d
r.toString
return r}return s.iK(a)},
iK(c1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9=this,c0=b9.r
b9.r=c1
s=b9.b
r=s.a
q=r.a
p=s.e
o=s.b
n=r.b
m=s.f
l=s.d
k=s.c
j=b9.d
if(j==null)j=b9.d=new Float32Array(k)
i=q.length
if(!(p>=0&&p<i))return A.a(q,p)
h=q[p]
if(c1<h){if(c0<h)return j
B.e.R(j,0,k,n,m)
return j}h=p+o-1
if(!(h>=0&&h<i))return A.a(q,h)
h=q[h]
if(c1>=h){if(c0>=h)return j
B.e.R(j,0,k,n,m+(o-1)*l)
return j}g=b9.f
h=p+g
f=h+1
if(!(f<i))return A.a(q,f)
if(c1>=q[f]){++g
h=p+g+1
if(!(h<i))return A.a(q,h)
g=b9.f=c1>=q[h]?A.ne(q,p,c1,g+1,o-1):g}else{if(!(h<i))return A.a(q,h)
if(c1<q[h]){g=A.ne(q,p,c1,0,g)
b9.f=g}}e=m+g*l
h=r.c
f=s.w
d=f+g
if(!(d>=0&&d<h.length))return A.a(h,d)
c=h[d]
if((c&1)!==0){r=p+g
if(!(r<i))return A.a(q,r)
if(c0>=q[r]){++r
if(!(r<i))return A.a(q,r)
r=c0<q[r]}else r=!1
if(r)return j
B.e.R(j,0,k,n,e)
return j}b=m+s.hv(g)
h=p+g
if(!(h<i))return A.a(q,h)
a=q[h];++h
if(!(h<i))return A.a(q,h)
a0=q[h]-a
a1=a0<=0?0:(c1-a)/a0
if(a1<=0){B.e.R(j,0,k,n,e)
return j}if(!(a1<1)){B.e.R(j,0,k,n,b)
return j}i=s.y
h=(i&1)!==0
r=r.c
a2=r.length
if(h){if(!(d<a2))return A.a(r,d)
a3=r[d]>>>8<<2>>>0}else{f=f+2*o+g
if(!(f>=0&&f<a2))return A.a(r,f)
a3=r[f]}if(h){if(!(d<a2))return A.a(r,d)
a4=B.b.K(r[d],4)&15}else{if(!(d<a2))return A.a(r,d)
a4=B.b.K(r[d],4)}r=(c&8)===0
a5=!r
a6=s.jB(g)
if(r)h=a6==null&&a4>1
else h=!0
a7=h?a1:s.dY(a3,a1)
if(a6!=null)a6.hU(A.nf(a7),j)
else if((b9.c&2)!==0){a8=A.nf(a7)
a9=$.ld()
b0=$.mm()
for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=B.b.L(B.d.V(n[h]*255),0,255)
if(!(h>=0&&h<256))return A.a(a9,h)
b2=a9[h]
h=b+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=B.b.L(B.d.V(n[h]*255),0,255)
if(!(h>=0&&h<256))return A.a(a9,h)
b3=b2+(a9[h]-b2)*a8
if(b3<=0){i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=0}else if(b3>=1){i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=1}else if(b3<=0.0031308){i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b3*12.92}else{b4=b3*4096
b5=B.d.b0(b4)
if(b5>=4096){i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=1}else{if(!(b5>=0))return A.a(b0,b5)
b6=b0[b5]
h=b0[b5+1]
i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b6+(h-b6)*(b4-b5)}}}}else if((i&2)!==0)if(a4<=1||a5){if(r){if(a7===0){B.e.R(j,0,k,n,e)
return j}if(a7===1){B.e.R(j,0,k,n,b)
return j}}r=!1
if(e>=0)if(b>=0){r=n.length
r=e+k<=r&&b+k<=r}if(r)A.q3(n,j,e,b,k,a7)
else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
b7=n[h]
h=b+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b7+(h-b7)*a7}}else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){b8=s.dY(a3+4*B.b.aj(b1,a4),a1)
h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
b7=n[h]
h=b+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=b7+(h-b7)*b8}else if(a4<=1||a5){r=!1
if(e>=0)if(b>=0){r=n.length
r=e+k<=r&&b+k<=r}if(r)A.q2(n,j,e,b,k,a7)
else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
f=b+b1
if(!(f>=0&&f<r))return A.a(n,f)
f=A.dl(h,n[f],a7)
i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=f}}else for(r=n.length,i=j.$flags|0,b1=0;b1<k;++b1){b8=s.dY(a3+4*B.b.aj(b1,a4),a1)
h=e+b1
if(!(h>=0&&h<r))return A.a(n,h)
h=n[h]
f=b+b1
if(!(f>=0&&f<r))return A.a(n,f)
f=A.dl(h,n[f],b8)
i&2&&A.d(j)
if(!(b1<j.length))return A.a(j,b1)
j[b1]=f}return j}}
A.f4.prototype={
ia(a,b,c,d,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.a,e=a.length
if(!(b>=0&&b<e))return A.a(a,b)
s=a[b]
f.$flags&2&&A.d(f)
r=f.length
if(0>=r)return A.a(f,0)
f[0]=s
s=b+1
if(!(s<e))return A.a(a,s)
q=a[s]
if(1>=r)return A.a(f,1)
f[1]=q
q=a[b]
p=d.length
if(!(a0>=0&&a0<p))return A.a(d,a0)
q=A.ez(q+d[a0])
if(2>=r)return A.a(f,2)
f[2]=q
s=a[s]
q=a0+1
if(!(q<p))return A.a(d,q)
q=A.ez(s+d[q])
if(3>=r)return A.a(f,3)
f[3]=q
if(!(c>=0&&c<e))return A.a(a,c)
q=a[c]
s=a0+2
if(!(s<p))return A.a(d,s)
s=A.ez(q+d[s])
if(4>=r)return A.a(f,4)
f[4]=s
s=c+1
if(!(s<e))return A.a(a,s)
e=a[s]
q=a0+3
if(!(q<p))return A.a(d,q)
q=A.ez(e+d[q])
if(5>=r)return A.a(f,5)
f[5]=q
q=a[c]
if(6>=r)return A.a(f,6)
f[6]=q
s=a[s]
if(7>=r)return A.a(f,7)
f[7]=s
o=f[0]
n=f[1]
for(f=g.b,e=f.length,s=e-1,m=1;m<e;++m,n=k,o=l){a0=m/s
l=g.cc(a0,0)
k=g.cc(a0,1)
j=l-o
i=k-n
h=Math.sqrt(j*j+i*i)
r=f[m-1]
r=A.ez(r+(isFinite(h)?h:0))
f.$flags&2&&A.d(f)
f[m]=r}},
cc(a,b){var s,r,q,p,o,n=1-a,m=this.a,l=m.length
if(!(b<l))return A.a(m,b)
s=m[b]
r=3*n
q=2+b
if(!(q<l))return A.a(m,q)
q=m[q]
p=4+b
if(!(p<l))return A.a(m,p)
p=m[p]
o=6+b
if(!(o<l))return A.a(m,o)
return A.ez(n*n*n*s+r*n*a*q+r*a*a*p+a*a*a*m[o])},
hU(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
if(a<=0){s=h.a
r=s.length
if(0>=r)return A.a(s,0)
q=s[0]
b.$flags&2&&A.d(b)
p=b.length
if(0>=p)return A.a(b,0)
b[0]=q
if(1>=r)return A.a(s,1)
s=s[1]
if(1>=p)return A.a(b,1)
b[1]=s
return}if(a>=1){s=h.a
r=s.length
if(6>=r)return A.a(s,6)
q=s[6]
b.$flags&2&&A.d(b)
p=b.length
if(0>=p)return A.a(b,0)
b[0]=q
if(7>=r)return A.a(s,7)
s=s[7]
if(1>=p)return A.a(b,1)
b[1]=s
return}s=h.b
o=B.e.ga3(s)*a
r=s.length
n=r-1
for(m=n,l=0;l+1<m;){k=B.b.K(l+m,1)
if(!(k<r))return A.a(s,k)
if(s[k]<=o)l=k
else m=k}if(!(m>=0&&m<r))return A.a(s,m)
q=s[m]
if(!(l>=0&&l<r))return A.a(s,l)
s=s[l]
j=q-s
i=(l+(j===0?0:(o-s)/j))/n
s=h.cc(i,0)
b.$flags&2&&A.d(b)
r=b.length
if(0>=r)return A.a(b,0)
b[0]=s
s=h.cc(i,1)
b.$flags&2&&A.d(b)
if(1>=r)return A.a(b,1)
b[1]=s}}
A.eF.prototype={
ghF(){var s=this.a,r=J.A(s)
return A.j(A.R(r.h(s,0)))===1||A.j(A.R(r.h(s,0)))===7||A.j(A.R(r.h(s,0)))===8||A.j(A.R(r.h(s,0)))===9},
hs(a){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=this.a,f=J.A(g),e=A.j(A.R(f.h(g,0)))
A:{if(9===e){s=A.E(f.h(g,1))
r=a==null?t.Z.a(f.h(g,2)):a
q=A.j(A.R(f.h(g,6)))
p=f.h(g,7)==null?h:A.E(f.h(g,7))
o=A.az(f.h(g,3))
n=f.gl(g)>8&&A.az(f.h(g,8))
m=f.h(g,5)==null?B.H:A.pb(t.j.a(B.B.bY(A.E(f.h(g,5)),h)))
s=new A.f2([1,r,s,new A.c5(m,n,o,A.az(f.h(g,4))?B.q:B.a_),q,p])
g=s
break A}if(0===e){s=f.h(g,1)==null?h:A.E(f.h(g,1))
r=A.j(A.R(f.h(g,2)))
r=new A.f0([0,A.az(f.h(g,3)),s,0,r])
g=r
break A}if(1===e||7===e||8===e){s=A.E(f.h(g,1))
r=a==null?t.Z.a(f.h(g,2)):a
q=A.az(f.h(g,3))
if(A.j(A.R(f.h(g,0)))===8&&f.gl(g)>5){p=A.i([],t.e)
for(o=t.N,n=t.f.a(B.B.bY(A.E(f.h(g,5)),h)).dT(0,o,t.S).gb8(),n=n.gG(n),m=t.g2;n.u();){l=n.gB()
k=l.a
if(k.length===0)A.k(A.a0("Empty slot ID",h))
j=A.fD([k],!1,o)
j.$flags=3
l=l.b
if(l<0||l>16777215)A.k(A.ac(l,0,16777215,"rgb",h))
p.push(A.mQ(new A.bI(B.A,j,h),B.p,A.i([l],m),B.N,B.a0,B.a1))}p=A.mF(p)}else p=B.H
if(A.j(A.R(f.h(g,0)))!==7)g=A.j(A.R(f.h(g,0)))===8&&A.az(f.h(g,4))
else g=!0
f=new A.eZ([1,r,s,new A.c5(p,!1,q,g?B.q:B.a_)])
g=f
break A}if(2===e){s=A.j(A.R(f.h(g,1)))
r=A.E(f.h(g,2))
q=A.E(f.h(g,3))
p=A.R(f.h(g,4))
o=A.j(A.R(f.h(g,5)))
n=A.j(A.R(f.h(g,6)))
m=A.j(A.R(f.h(g,7)))
l=A.j(A.R(f.h(g,8)))
n=new A.eT([2,q,r,p,o,m,A.az(f.h(g,9)),s,l,n])
g=n
break A}if(5===e){s=A.j(A.R(f.h(g,1)))
r=A.E(f.h(g,2))
q=A.E(f.h(g,3))
p=A.j(A.R(f.h(g,4)))
o=A.j(A.R(f.h(g,5)))
n=A.R(f.h(g,6))
m=A.R(f.h(g,7))
l=A.j(A.R(f.h(g,8)))
k=A.j(A.R(f.h(g,9)))
i=A.j(A.R(f.h(g,10)))
l=new A.eU([5,q,r,m,k,A.az(f.h(g,11)),s,n,o,p,i,l])
g=l
break A}if(4===e){g=B.bd
break A}g=A.k(B.aq)}return g},
kf(){return this.hs(null)}}
A.kW.prototype={
$3(a,b,c){var s=$.ae,r=$.dI
return new A.aL(this.a.gbZ()-a,s-b.a-c,r-b.b)},
$S:64}
A.kV.prototype={
$1(a){var s,r=this.b
if(r.gt().length<a){s=Math.max(65536,r.gt().length)
while(s<a)s*=2
this.a.f=0
r.aN(s,0)}},
$S:22}
A.kY.prototype={
$1(a){return A.iy(this.a.gt(),0,a)},
$S:66}
A.kU.prototype={
$1(a){return new Uint32Array(a)},
$S:67}
A.kX.prototype={
$2(a,b){return A.iy(a,0,b)},
$S:68}
A.kZ.prototype={
$1(a){var s,r=this,q=r.b,p=q.gt().length>262144||r.a.c.length>262144
if(!p){r.a.f=0
return}if(a<=65536){s=r.a
if(++s.f>=16){s.f=0
if(q.gt().length>262144)q.aN(65536,0)
if(s.c.length>262144)s.c=new Uint32Array(65536)}}else r.a.f=0},
$S:22}
A.l_.prototype={
$0(){var s=this.a
if(++s.e===16){this.b.em(!0)
if(s.c.length>65536)s.c=new Uint32Array(0)}},
$S:0}
A.l2.prototype={
$4$poster(a,b,c,d){if(this.a.d===0||!this.b.a5(a))return
return},
$S:9}
A.la.prototype={
$4$poster(a,b,c,d){var s,r,q,p,o,n=this.a,m=n.H(0,a)
if(m==null)return
n.j(0,a,m)
n=this.b
s=n.h(0,a)
r=(s==null?0:s)+1
n.j(0,a,r)
n=this.c
q=n.h(0,a)
if(q==null){q=A.B(t.N,t.oQ)
n.j(0,a,q)}p=d?1:c
o=q.h(0,b)
q.j(0,b,new A.eW(r,o==null?p:Math.max(o.b,p)))
if(q.gl(q)>1)q.aO(0,new A.lb(b,r))},
$S:9}
A.lb.prototype={
$2(a,b){A.E(a)
t.oQ.a(b)
return a!==this.a&&this.b-b.a>32},
$S:70}
A.l1.prototype={
$4$poster(a,b,c,d){var s,r,q,p,o,n,m=this,l=m.a
if(!l.a5(a))return
s=m.b
r=s.h(0,a)
if(r!=null&&r.gac(r))for(q=r.gb8(),q=q.gG(q),p=m.c;q.u();){o=q.gB()
if(!p.hC(o.a,o.b.b))return}else{q=d?1:c
if(!m.c.hC(b,q))return}s.H(0,a)
m.d.H(0,a)
n=l.H(0,a)
if(n==null)return
m.e.eg(n)},
$S:9}
A.l0.prototype={
$2(a,b){var s,r,q,p,o,n,m,l=this,k=l.a,j=k.H(0,a)
if(j!=null)l.b.eg(j)
s=l.c
s.H(0,a)
r=l.d
r.H(0,a)
l.e.H(0,a)
for(q=l.b,p=A.m(k).i("ag<1>");k.a>=24;){o=new A.ag(k,p).gG(0)
if(!o.u())A.k(A.af())
n=o.gB()
m=k.H(0,n)
m.toString
s.H(0,n)
r.H(0,n)
q.eg(m)}k.j(0,a,b)},
$S:71}
A.l9.prototype={
$2(a,b){var s=this.a.h(0,b),r=s==null?new A.eX(3,b,a):new A.cm(1,s,a)
this.b.ae(r)},
$S:72}
A.l8.prototype={
$11$contentKey$entryKey$frameIndex$frameStep$height$poster$reqId$startFrame$surfaceHandle$totalFrames$width(a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this
try{s=A.md(a8,b5,a9)
r=b6*b0
q=b4===0
if(!q)if(a5.a.d!==0){a=a5.e
a.gt()
p=0
o=p!==0?a.gt().length:0
n=0
if(n!==0){a5.c.$0()
a5.f.$4$poster(a6,a7,b5,b1)
a=n>0?1:0
a5.d.ae(new A.co([6,a,a8,n>0,0,b2,0]))
return}}a=a5.r
if(a.a!=null){a5.w.$1(r)
a0=a5.e
if(a.en(a0.gt(),a7,s,b0,b1,b5,b6)){m=q?0:-1
if(a5.a.d!==0)a0.gt()
a5.c.$0()
a=q||m>0?1:0
a5.d.ae(new A.co([6,a,a8,m>0,0,b2,0]))
return}}l=a5.x.h(0,a6)
if(l==null){a5.y.$2(b2,a6)
return}a=!b1
a1=!1
if(a)if(b5>1){a0=l.e
a0=(a0.gN()||a0.k2!=null)&&s>=0&&s<b5
a1=a0}k=a1
j=k?l.e.dS(s,b5):s
if(j!==s&&a5.a.d!==0)if(!q){a0=a5.e
a0.gt()
i=0
h=i!==0?a0.gt().length:0
g=0
if(g!==0){a5.c.$0()
a=g>0?1:0
a5.d.ae(new A.co([6,a,a8,g>0,0,b2,0]))
return}}a0=a5.a
a0.e=0
a5.z.$4$poster(a6,a7,b5,b1)
a5.w.$1(r)
if(!a||a9<=0||b5<=1)a2=b3
else{a=l.e.e
a===$&&A.J()
a2=a+j}f=a2
a=a5.Q
e=a.gbZ()
a3=a5.e
A.m_(l.gbN(),f,a3,b6,b0,a5.as,null)
d=a.gbZ()-e
c=q?0:-1
if(a0.d!==0){a3.gt()
if(j!==s)a3.gt()
a5.f.$4$poster(a6,a7,b5,b1)}a5.at.$1(r)
a5.d.ae(new A.co([6,0,a8,c>0,d,b2,1]))}catch(a4){b=A.aB(a4)
a5.d.ae(new A.cm(1,J.bn(b),b2))}},
$S:73}
A.l3.prototype={
$13$cancelSlot$cancelToken$contentKey$entryKey$frameStep$height$poster$reqId$startFrame$stripCount$stripStart$totalFrames$width(o3,o4,o5,o6,o7,o8,o9,p0,p1,p2,p3,p4,p5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,o0,o1=this,o2=null
try{m0={}
m1=o3>=0
if(m1&&0!==o4){o1.a.ae(new A.dw(5,p0,o1.b.at))
return}s=A.aY(p2,o2,!1,t.bT)
r=!0
for(q=0,m2=o1.b;q<p2;++q){p=A.md(p3+q,p4,o7)
o=m2.kN(o6,p)
if(o==null){r=!1
break}B.a.j(s,q,o)}if(r){n=new Uint8Array(p2)
m=A.i([],t.p9)
l=!1
k=p5
j=o8
i=-1
h=-1
for(g=0;g<p2;++g){m3=s
m4=g
if(!(m4<m3.length))return A.a(m3,m4)
m4=m3[m4]
m4.toString
f=m4
e=-1
for(d=0;d<m.length;++d){m3=m
m4=d
if(!(m4<m3.length))return A.a(m3,m4)
c=m3[m4]
m3=!0
if(c.a.c!==f.a.c)if(!(c.a.c.a===B.m&&f.a.c.a===B.m))m3=(f.a.d!==0||f.a.e!==0)&&c.a.d===f.a.d&&c.a.e===f.a.e&&c.kM(f)
if(m3){e=d
break}}if(e>=0){m3=n
m4=g
m5=e
m3.$flags&2&&A.d(m3)
if(!(m4<m3.length))return A.a(m3,m4)
m3[m4]=m5}else{b=m.length
B.a.k(m,f)
m3=n
m4=g
m3.$flags&2&&A.d(m3)
if(!(m4<m3.length))return A.a(m3,m4)
m3[m4]=b
if(f.a.c.a!==B.m){l=!0
if(f.a.c.d<k)k=f.a.c.d
if(f.a.c.e<j)j=f.a.c.e
if(f.a.c.f>i)i=f.a.c.f
if(f.a.c.r>h)h=f.a.c.r}}}if(!l){o1.a.ae(new A.cl([4,p2,0,0,0,0,-1,o6,0,0,0,0,new Uint8Array(0),0,p0,null,p2,0,p3,0,0,0,0,m2.at]))
return}a=null
a0=null
a1=null
a2=null
a3=A.o4(p5,o8,k,j,i,h)
a=a3.a[2]
a0=a3.a[3]
a1=a3.a[1]
a2=a3.a[0]
a4=m.length
a5=a4>1?1:0
m3=a2
if(typeof m3!=="number")return A.P(m3)
a6=a4*m3+(a4-1)*a5
m3=a1
if(typeof m3!=="number")return m3.aX()
a7=m3*a6
a8=a7<<2>>>0
a9=!0
b0=null
b1=o1.c.$1(a7)
for(b2=0;b2<a4;++b2){m3=m
m4=b2
if(!(m4<m3.length))return A.a(m3,m4)
b3=m3[m4]
m4=b2
m3=a2
if(typeof m3!=="number")return m3.hS()
m5=a1
if(typeof m5!=="number")return A.P(m5)
b4=m4*(m3+a5)*m5
m6=!0
if(b3.a.c.a!==B.m){m3=b3.a.c
m3=m3.a===B.m?0:m3.f-m3.d+1
m4=a1
if(typeof m4!=="number")return A.P(m4)
if(m3>=m4){m3=b3.a.c
m3=m3.a===B.m?0:m3.r-m3.e+1
m4=a2
if(typeof m4!=="number")return A.P(m4)
m4=m3<m4
m6=m4}}b5=m6
m3=a1
if(b3.a.c.a===B.m)m4=0
else{m4=a
if(typeof m4!=="number")return A.P(m4)
m4=b3.a.c.d-m4}if(b3.a.c.a===B.m)m5=0
else{m5=a0
if(typeof m5!=="number")return A.P(m5)
m5=b3.a.c.e-m5}b6=m2.ke(b3,b1,b4,m3,m4,m5,!0)
if(!b6){a9=!1
break}}b0=b1
if(a9){k9=b0
k9.toString
b7=o1.d.$2(k9,a7)
b8=m2.w
b9=2654435769
c0=2246822507
if(b8)for(c1=0;c1<a4;++c1){k9=m
l0=c1
if(!(l0<k9.length))return A.a(k9,l0)
c2=k9[l0].a.d
l0=m
k9=c1
if(!(k9<l0.length))return A.a(l0,k9)
c3=l0[k9].a.e
if(c2===0&&c3===0){b8=!1
break}c4=A.hB(b9,c0,c2,c3)
c5=null
c6=null
c5=c4.a
c6=c4.b
b9=c5
c0=c6}c7=null
c8=null
if(!b8){c7=0
c8=0}else{c5=b9
c6=c0
k9=a
if(typeof k9!=="number")return k9.ba()
l0=a0
if(typeof l0!=="number")return l0.ba()
l4=a1
if(typeof l4!=="number")return l4.ba()
l5=a2
if(typeof l5!=="number")return l5.ba()
c9=A.hB(c5,c6,(k9&65535|(l0&65535)<<16)>>>0,(l4&65535|(l5&65535)<<16)>>>0)
d0=null
d1=null
d0=c9.a
d1=c9.b
b9=d0
c0=d1
d2=A.my(b9,c0,a4)
d3=null
d4=null
d3=d2.a
d4=d2.b
c7=d3
c8=d4}c5=m2.at
c6=a2
d0=a1
d1=a
d3=a0
d4=c7
k9=c8
l0=a4===p2?o2:n
o1.a.ae(new A.cl([4,p2,c6,d0,d1,d3,-1,o6,d4,k9,0,0,b7,0,p0,l0,p2,a6,p3,a1,a8,a4,0,c5]))
o1.e.$1(a7)
o1.f.$4$poster(o5,o6,p4,o9)
return}}d5=p2>1?1:0
d6=p2*o8+(p2-1)*d5
d7=p5*d6
d8=p5*o8
o1.r.$1(d7)
c5=o1.w
d9=new A.l7(c5)
e0=0
m0.a=0
m0.b=-1
e1=0
e2=0
e3=0
e4=new Uint8Array(p2)
c6=t.S
e5=A.aY(p2,0,!1,c6)
e6=A.aY(p2,0,!1,c6)
e7=A.aY(p2,0,!1,c6)
e8=A.aY(p2,!1,!1,t.y)
e9=A.aY(p2,0,!1,c6)
f0=A.aY(p2,0,!1,c6)
f1=A.aY(p2,0,!1,c6)
f2=A.aY(p2,0,!1,c6)
m0.c=0
m0.d=-1
m0.e=!1
m0.f=p5
m0.r=o8
m0.w=m0.x=-1
f3=new A.l5(m0,e8,e6,e7,e9,f0,f1,f2,e5,d9,d8)
f4=new A.l4(m0,f3,e5,e6,e7,e8,e9,f0,f1,f2)
f5=null
f6=null
f7=null
o1.x.$4$poster(o5,o6,p4,o9);++m2.ay
try{for(f8=0,d0=o1.Q,d1=o1.as,d3=o1.at,d4=o1.ax,m3=!o9,m4=o1.y,m5=0!==o4,m7=p4>1,m8=t.a;f8<p2;++f8){if(m1&&m5){o1.a.ae(new A.dw(5,p0,m2.at))
o1.e.$1(d7)
return}f9=A.md(p3+f8,p4,o7)
m9=f6
g0=m9==null?o2:m9.h(0,f9)
if(g0!=null){m9=e4
n0=f8
m9.$flags&2&&A.d(m9)
if(!(n0<m9.length))return A.a(m9,n0)
m9[n0]=g0;++m0.a
continue}g1=m0.c*(o8+d5)
g2=g1*p5
g3=m2.eo(g2,d9.$0(),o6,f9,o8,o9,p4,p5)
if(g3){++m0.a
m9=m2.ch
n0=m2.CW
n1=m2.cy
n2=m2.db
n3=m2.dx
g4=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(m9,n0,g2,n1,m2.dy,m2.fr,n2,n3)
n3=e4
n2=f8
n3.$flags&2&&A.d(n3)
if(!(n2<n3.length))return A.a(n3,n2)
n3[n2]=g4
n2=f6
if(n2==null){n4=A.B(c6,c6)
f6=n4
m9=n4}else m9=n2
m9.j(0,f9,g4)
continue}if(f5==null)f5=m4.H(0,o5)
if(f5==null){o1.z.$2(p0,o5)
return}m4.j(0,o5,f5)
n5=!1
if(m3)if(m7){m9=f5.e.e
m9===$&&A.J()
m9=p1===m9&&f9>=0&&f9<p4
n5=m9}g5=n5
g6=g5?f5.e.dS(f9,p4):f9
if(g6!==f9){g7=new A.l6(m0,m2,o6,p5,o8,p4,o9,g6,f9,d9,d0)
m9=f7
n6=m9==null?o2:m9.h(0,g6)
if(n6==null){m9=f6
n6=m9==null?o2:m9.h(0,g6)}g8=n6
if(g8!=null){m9=e5
n0=g8
if(n0>>>0!==n0||n0>=m9.length)return A.a(m9,n0)
g9=m9[n0]
n0=e8
m9=g8
if(m9>>>0!==m9||m9>=n0.length)return A.a(n0,m9)
m9=n0[m9]
n0=e9
n1=g8
if(n1>>>0!==n1||n1>=n0.length)return A.a(n0,n1)
n1=n0[n1]
n0=f0
n2=g8
if(n2>>>0!==n2||n2>=n0.length)return A.a(n0,n2)
n2=n0[n2]
n0=f1
n3=g8
if(n3>>>0!==n3||n3>=n0.length)return A.a(n0,n3)
n3=n0[n3]
n0=f2
n7=g8
if(n7>>>0!==n7||n7>=n0.length)return A.a(n0,n7)
g7.$2(g9,new A.bX([m9,n3,n0[n7],n1,n2]))
n2=e4
n1=f8
n2.$flags&2&&A.d(n2)
if(!(n1<n2.length))return A.a(n2,n1)
n2[n1]=g8
n1=f6
if(n1==null){n4=A.B(c6,c6)
f6=n4
m9=n4}else m9=n1
m9.j(0,f9,g8)
continue}if(m2.eo(g2,d9.$0(),o6,g6,o8,o9,p4,p5)){h0=m2.ch
h1=m2.CW
m9=m2.cy
n0=m2.db
n1=m2.dx
h2=new A.bX([m9,m2.dy,m2.fr,n0,n1])
g7.$2(g2,h2)
n1=h2.a[0]
n0=h2.a[3]
m9=h2.a[4]
h3=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(h0,h1,g2,n1,h2.a[1],h2.a[2],n0,m9)
m9=e4
n0=f8
m9.$flags&2&&A.d(m9)
if(!(n0<m9.length))return A.a(m9,n0)
m9[n0]=h3
n0=f6
if(n0==null){n4=A.B(c6,c6)
f6=n4
m9=n4}else m9=n0
m9.j(0,f9,h3)
m9=f7
if(m9==null){n8=A.B(c6,c6)
f7=n8
m9=n8}m9.j(0,g6,h3)
continue}}h4=p1+g6
h5=c5.i_(0,g2,d8)
h6=d1.gbZ()
h7=new A.du($.ae,$.dI)
h8=0
A.m_(f5.gbN(),h4,h5,p5,o8,d3,o2)
h9=d4.$3(h6,h7,h8)
e1+=h9.a
e2+=h9.b
e3+=h9.c;++e0
m9=h5
if(m9.e)m9=$.hw()
else{n0=m9.c
if(n0!=null){n1=m8.a(A.G($.q.memory).buffer)
n9=m9.b
m9=new Uint32Array(n1,n0,n9)}else{m9=m9.d
m9.toString}}i0=A.oc(m9,p5,o8,0)
i1=m2.d0(i0,o6,g6,o8,o9,d0,g2,d9.$0(),p4,p5)
if(i1.a[2]>m0.b)m0.b=i1.a[2]
if(g6!==f9){i2=m2.cv(o6,g6,o8,o9,f9,p4,p5)
if(i2.a[1]>m0.b)m0.b=i2.a[1]}m9=i1.a[3]
n0=i1.a[4]
n1=i0.a[0]
n2=i0.a[3]
n3=i0.a[4]
i3=f4.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(m9,n0,g2,n1,i0.a[1],i0.a[2],n2,n3)
n3=e4
n2=f8
n3.$flags&2&&A.d(n3)
if(!(n2<n3.length))return A.a(n3,n2)
n3[n2]=i3
n2=f6
if(n2==null){n4=A.B(c6,c6)
f6=n4
m9=n4}else m9=n2
m9.j(0,f9,i3)
if(g5){m9=f7
if(m9==null){n8=A.B(c6,c6)
f7=n8
m9=n8}m9.j(0,g6,i3)}}}finally{m2.kl()}if(!m0.e){c5=new Uint8Array(0)
c6=e0
d0=m0.a
d1=m0.b
m2=m2.at
d3=e1
d4=e2
o1.a.ae(new A.cl([4,d0,0,0,0,0,d1,o6,0,0,e3,d4,c5,d3,p0,null,p2,0,p3,0,0,0,c6,m2]))
o1.e.$1(d7)
o1.f.$4$poster(o5,o6,p4,o9)
return}i4=null
i5=null
i6=null
i7=null
i8=A.o4(p5,o8,m0.f,m0.r,m0.x,m0.w)
i4=i8.a[2]
i5=i8.a[3]
i6=i8.a[1]
i7=i8.a[0]
c5=m0.c
i9=c5>1?1:0
c6=i7
if(typeof c6!=="number")return A.P(c6)
j0=c5*c6+(c5-1)*i9
c6=i6
if(typeof c6!=="number")return c6.aX()
j1=c6*j0
j2=j1<<2>>>0
c5=c5===p2
j3=c5?o2:e4
j4=i4===0&&i5===0&&i6===p5&&i7===o8&&c5
j5=d9.$0()
j6=null
if(j4){if(i9>0)for(j7=1;j7<m0.c;++j7){j8=(j7*(o8+i9)-1)*p5
A.fM(j5,j8,p5)}j6=new Uint8Array(A.by(o1.ay.$1(j1)))}else{j9=o1.c.$1(j1)
for(k0=0;k0<m0.c;++k0){c5=k0
c6=i7
if(typeof c6!=="number")return c6.hS()
d0=i6
if(typeof d0!=="number")return A.P(d0)
k1=c5*(c6+i9)*d0
d0=e5
c6=k0
if(!(c6<d0.length))return A.a(d0,c6)
A.m9(j5,d0[c6],p5,j9,k1,i6,i4,i5,i6,i7)}j6=o1.d.$2(j9,j1)}k2=m2.w
k3=2654435769
k4=2246822507
if(k2)for(k5=0,c5=m0.c;k5<c5;++k5){c6=e6
d0=k5
if(!(d0<c6.length))return A.a(c6,d0)
k6=c6[d0]
d0=e7
c6=k5
if(!(c6<d0.length))return A.a(d0,c6)
k7=d0[c6]
if(k6===0&&k7===0){k2=!1
break}k8=A.hB(k3,k4,k6,k7)
k9=null
l0=null
k9=k8.a
l0=k8.b
k3=k9
k4=l0}l1=null
l2=null
if(!k2){l1=0
l2=0}else{c5=k3
c6=k4
d0=i4
if(typeof d0!=="number")return d0.ba()
d1=i5
if(typeof d1!=="number")return d1.ba()
d3=i6
if(typeof d3!=="number")return d3.ba()
d4=i7
if(typeof d4!=="number")return d4.ba()
l3=A.hB(c5,c6,(d0&65535|(d1&65535)<<16)>>>0,(d3&65535|(d4&65535)<<16)>>>0)
l4=null
l5=null
l4=l3.a
l5=l3.b
k3=l4
k4=l5
l6=A.my(k3,k4,m0.c)
l7=null
l8=null
l7=l6.a
l8=l6.b
l1=l7
l2=l8}c5=e0
c6=m0.a
d0=m0.b
m2=m2.at
d1=e1
d3=e2
d4=e3
k9=m0.c
o1.a.ae(new A.cl([4,c6,i7,i6,i4,i5,d0,o6,l1,l2,d4,d3,j6,d1,p0,j3,p2,j0,p3,i6,j2,k9,c5,m2]))
o1.e.$1(d7)
o1.f.$4$poster(o5,o6,p4,o9)}catch(o0){l9=A.aB(o0)
o1.a.ae(new A.cm(1,J.bn(l9),p0))}},
$S:74}
A.l7.prototype={
$0(){return this.a.gt()},
$S:75}
A.l5.prototype={
$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a6,a7,a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this
if(a9)return a5.a.d
if(a6===0&&a7===0)return-1
for(s=0,p=a5.a,o=a5.z,n=a5.x,m=n.length,l=a5.y,k=a5.b,j=k.length,i=a5.c,h=i.length,g=a5.d,f=g.length,e=a5.e,d=e.length,c=a5.f,b=c.length,a=a5.r,a0=a.length,a1=a5.w,a2=a1.length;s<p.c;++s){a3=s
if(!(a3<j))return A.a(k,a3)
a4=!0
if(!k[a3]){a3=s
if(!(a3<h))return A.a(i,a3)
if(i[a3]===a6){a3=s
if(!(a3<f))return A.a(g,a3)
if(g[a3]===a7){a3=s
if(!(a3<d))return A.a(e,a3)
if(e[a3]===b2){a3=s
if(!(a3<b))return A.a(c,a3)
if(c[a3]===b3){a3=s
if(!(a3<a0))return A.a(a,a3)
if(a[a3]===b0){a3=s
if(!(a3<a2))return A.a(a1,a3)
a3=a1[a3]!==b1}else a3=a4}else a3=a4}else a3=a4}else a3=a4}else a3=a4}else a3=a4
if(a3)continue
a3=s
if(!(a3<m))return A.a(n,a3)
r=n[a3]
q=l.$0()
if(A.oi(q,r,q,a8,o))return s}return-1},
$S:23}
A.l4.prototype={
$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a,b,c,d,e,f,g,h){var s,r,q=this,p=q.b.$8$curFpHi$curFpLo$curSlotPxOffset$isEmpty$maxX$maxY$minX$minY(a,b,c,d,e,f,g,h)
if(p>=0)return p
r=q.a
s=r.c++
B.a.j(q.c,s,c)
B.a.j(q.d,s,a)
B.a.j(q.e,s,b)
B.a.j(q.f,s,d)
B.a.j(q.r,s,g)
B.a.j(q.w,s,h)
B.a.j(q.x,s,e)
B.a.j(q.y,s,f)
if(d){if(r.d<0)r.d=s}else{r.e=!0
if(g<r.f)r.f=g
if(h<r.r)r.r=h
if(e>r.x)r.x=e
if(f>r.w)r.w=f}return s},
$S:23}
A.l6.prototype={
$2(a,b){var s,r=this,q=r.b,p=r.c,o=r.d,n=r.e,m=r.f,l=r.r,k=r.x,j=q.cv(p,r.w,n,l,k,m,o)
if(j.a[0]){q=r.a
if(j.a[1]>q.b)q.b=j.a[1];++q.a}else{s=q.d0(b,p,k,n,l,r.z,a,r.y.$0(),m,o)
q=r.a
if(s.a[2]>q.b)q.b=s.a[2];++q.a}},
$S:77}
A.kS.prototype={
$1(j5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,j0,j1,j2,j3=this,j4=null
A:{if(j5==null){b9=j3.b
b9.dX()
b9.ho()
j3.c.n(0)
j3.d.n(0)
j3.e.n(0)
b9=j3.f
b9.hL()
b9.hy=null
c0=b9.a
c0.ax=null
c1=c0.at
if(c1!=null)c1.kV()
c0.at=null
c0.Q=c0.as=!0
c0.ch=c0.ay=null
b9.fJ()
b9.fK()
j3.r.a2()
b9=j3.a
b9.c=new Uint32Array(0)
c0=b9.x
if(c0!=null)c0.a2()
b9.x=null
j3.w.a.dW()
A.G(v.G.self).close()
return}c2=t.fA.b(j5)
c3=j4
c4=j4
c5=j4
c6=j4
b9=!1
if(c2){c0=j5.a
c7=c0[0]
if(0===c7){c8=c0[2]
if(t.bl.b(c8)){A.hm(c8)
c9=c0[3]
if(A.o(c9)){A.j(c9)
d0=c0[4]
if(A.o(d0)){A.j(d0)
d1=c0[1]
b9=A.bg(d1)
if(b9){A.az(d1)
c6=d1}c5=d0}c4=c9}c3=c8}}}else c7=j4
if(b9){b9=j3.b
b9.b=A.j(c5)
b9.j5(0)
b9.skL(c4)
b9.sk9(c6)
b9.hY(c3)
break A}if(t.os.b(j5)){if(c2)b9=c7
else{c7=A.z()
b9=c7
c2=!0}if(7===b9)A.z()}d2=t.gx.b(j5)
d3=j4
d4=j4
d5=!1
if(d2){if(c2)b9=c7
else{c7=A.z()
b9=c7
c2=!0}d3=1===b9
b9=d3
if(b9){d4=A.z()
d5=!0}}s=null
r=null
q=null
p=null
o=null
d6=j4
d7=!1
d8=j4
d9=!1
b9=!1
if(t.dc.b(j5)){e0=!0
if(d2)c0=d3
else{if(c2)c0=c7
else{c7=j5.a[0]
c0=c7
c2=!0}d3=1===c0
c0=d3
d2=!0}if(c0){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}d7=typeof c0=="string"
if(d7){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}s=A.E(c0)
c0=j5.a
d6=c0[1]
c1=t.D
if(c1.b(d6)){c1.a(d6)
r=d6
e1=c0[4]
if(A.o(e1)){q=A.j(e1)
e2=c0[5]
d9=t.bl.b(e2)
if(d9){p=A.hm(e2)
d8=c0[3]
b9=d8 instanceof A.c5
if(b9){t.mC.a(d8)
o=d8}}}}}}}if(b9){n=r.length===0&&j3.a.b==q?j3.a.a:j4
if(n==null&&r.length===0){j3.y.H(0,s)
return}try{b9=r
c0=o
c1=p
e3=n
if(c1==null)p=j4
else{p=new A.iK(A.B(t.N,t.A))
p.i9(t.P.a(B.B.bY(c1,j4)),c0)}a3=e3==null?j4:e3.jv(c0,p)
m=a3==null?A.mP(b9,c0,!1,j4,p):a3
if(n==null){b9=j3.a
b9.b=q
b9.a=m}j3.x.$2(s,m)}catch(e4){l=A.aB(e4)
b9=j3.y
if(b9.a>=24)b9.H(0,new A.ag(b9,A.m(b9).i("ag<1>")).gZ(0))
b9.j(0,s,J.bn(l))}break A}k=null
j=null
i=null
b9=!1
if(t.dN.b(j5)){e0=!0
if(d2)c0=d3
else{if(c2)c0=c7
else{c7=j5.a[0]
c0=c7
c2=!0}d3=1===c0
c0=d3}if(c0){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}if(typeof c0=="string"){if(d5)c0=d4
else{d4=j5.a[2]
c0=d4
d5=e0}k=A.E(c0)
if(d7)c0=d6
else{d6=j5.a[1]
c0=d6
d7=!0}c1=t.D
if(c1.b(c0)){j=c1.a(d7?d6:j5.a[1])
if(d9)b9=d8
else{d8=j5.a[3]
b9=d8
d9=!0}b9=b9 instanceof A.c5
if(b9){c0=d9?d8:j5.a[3]
i=t.mC.a(c0)}}}}}if(b9){try{h=null
b9=!1
if(j.length>=2){c0=j
if(0>=c0.length)return A.a(c0,0)
if(c0[0]===31){b9=j
if(1>=b9.length)return A.a(b9,1)
b9=b9[1]===139}}if(b9)throw A.b(B.ap)
h=j
j3.x.$2(k,A.mP(h,i,!1,j4,j4))}catch(e4){g=A.aB(e4)
b9=j3.y
if(b9.a>=24)b9.H(0,new A.ag(b9,A.m(b9).i("ag<1>")).gZ(0))
b9.j(0,k,J.bn(g))}break A}e5={}
e5.a=e5.b=e5.c=null
f=null
e=null
d=null
c=null
e5.d=e5.e=null
e6=j4
e7=j4
e8=!1
e9=j4
f0=!1
f1=j4
f2=!1
f3=j4
f4=!1
f5=j4
f6=!1
f7=j4
f8=!1
b9=!1
c0=j4
c1=j4
e3=j4
f9=j4
if(t.kE.b(j5)){e0=!0
if(c2)g0=c7
else{c7=j5.a[0]
g0=c7
c2=!0}g1=2===g0
if(g1){g0=j5.a
e6=g0[7]
e8=A.o(e6)
if(e8){A.j(e6)
e5.c=e6
e7=g0[2]
if(typeof e7=="string"){A.E(e7)
e5.b=e7
if(d5)c0=d4
else{d4=g0[1]
c0=d4
d5=e0}if(typeof c0=="string"){if(d5)c0=d4
else{d4=g0[1]
c0=d4
d5=e0}A.E(c0)
e5.a=c0
g2=g0[3]
f0=typeof g2=="number"
if(f0){f=A.R(g2)
e9=g0[4]
f2=A.o(e9)
if(f2){A.j(e9)
e=e9
f1=g0[9]
f4=A.o(f1)
if(f4){A.j(f1)
d=f1
f3=g0[5]
f6=A.o(f3)
if(f6){A.j(f3)
c=f3
f5=g0[8]
f8=A.o(f5)
if(f8){A.j(f5)
e5.e=f5
f7=g0[6]
b9=A.bg(f7)
if(b9){A.az(f7)
e5.d=f7
c1=f7}else c1=f9
e3=c1
c1=f5}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c1=e3
e3=f9}}else{c0=c1
c1=e3
e3=f9}f9=e3
e3=c1
c1=c0
c0=e7}}}}else g1=!1
if(b9){try{j3.z.$4$poster(c1,c0,e3,f9)
b9=d
g0=c
if(typeof b9!=="number")return b9.aX()
if(typeof g0!=="number")return A.P(g0)
b=b9*g0
a=b<<2>>>0
a0=null
j3.Q.$1(b)
g0=j3.as
a0=g0.$1(b)
b9=j3.b
g3=d
g4=c
g5=e
a1=b9.hN(a0,c0,g5,g4,f9,e3,g3)
a2=new A.kT(e5,j3.w,b9,a,j3.at,b,j3.ax)
if(a1){a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(a0,-1,b9.ch,b9.CW,0,0,0,!1)
return}c0=j3.c
a3=c0.H(0,c1)
if(a3==null){j3.ay.$2(e5.c,e5.a)
return}c0.j(0,e5.a,a3)
g6=!1
if(!e5.d)if(e5.e>1){c0=a3.e
if(c0.gN()||c0.k2!=null){c0=f
c1=a3.e.e
c1===$&&A.J()
e3=e
if(typeof e3!=="number")return A.P(e3)
if(c0===c1+e3){c0=e
if(typeof c0!=="number")return c0.b2()
if(c0>=0){c0=e
c1=e5.e
if(typeof c0!=="number")return c0.l8()
c1=c0<c1
c0=c1}else c0=g6}else c0=g6}else c0=g6
g6=c0}a4=g6
if(a4){c0=e
c1=e5.e
A.j(c0)
g7=a3.e.dS(c0,c1)}else g7=e
a5=g7
if(a5!==e){c0=e5.b
c1=d
e3=c
f9=e5.e
g3=e5.d
c1=b9.hN(a0,c0,a5,e3,g3,f9,c1)
c0=c1}else c0=!1
if(c0){c0=e5.b
c1=d
e3=c
f9=e5.e
a6=b9.cv(c0,a5,e3,e5.d,e,f9,c1)
a7=a6.a[0]?a6.a[2]:b9.ch
a8=a6.a[0]?a6.a[3]:b9.CW
b9=a0
c0=a6.a[1]>0?a6.a[1]:-1
a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(b9,c0,a7,a8,0,0,0,!1)
return}if(a5!==e){c0=a3.e.e
c0===$&&A.J()
g8=c0+a5}else g8=f
a9=g8
b0=j3.ch.gbZ()
b1=new A.du($.ae,$.dI)
b2=0
c0=j3.r
c1=d
e3=c
A.m_(a3.gbN(),a9,c0,c1,e3,j3.f,j4)
b3=j3.CW.$3(b0,b1,b2)
e3=e5.b
c1=d
f9=c
g3=e5.e
b4=b9.i2(e3,a5,f9,e5.d,j3.cx,c0.gt(),g3,c1)
b5=b4.a[2]
if(a5!==e){c0=e5.b
c1=d
e3=c
f9=e5.e
b6=b9.cv(c0,a5,e3,e5.d,e,f9,c1)
if(b6.a[1]>b5)b5=b6.a[1]}b7=null
b7=g0.$1(b)
b9=b7
c0=b5
c1=b3.a
e3=b3.b
f9=b3.c
a2.$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(b9,c0,b4.a[3],b4.a[4],f9,e3,c1,!0)}catch(e4){b8=A.aB(e4)
j3.w.ae(new A.cm(1,J.bn(b8),e5.c))}break A}g9=j4
h0=!1
h1=j4
h2=!1
h3=j4
h4=!1
h5=j4
h6=!1
h7=j4
h8=j4
s=j4
h9=j4
i0=j4
i1=j4
i2=j4
d=j4
c=j4
i3=j4
i4=j4
b9=!1
if(t.om.b(j5)){e0=!0
i5=!0
i6=!0
i7=!0
i8=!0
i9=!0
j0=!0
if(c2)c0=c7
else{c7=j5.a[0]
c0=c7
c2=!0}if(5===c0){if(g1)c0=e6
else{e6=j5.a[6]
c0=e6
g1=i5}if(A.o(c0)){if(g1)c0=e6
else{e6=j5.a[6]
c0=e6
g1=i5}A.j(c0)
if(e8)c1=e7
else{e7=j5.a[2]
c1=e7
e8=i6}if(typeof c1=="string"){if(e8)c1=e7
else{e7=j5.a[2]
c1=e7
e8=i6}A.E(c1)
if(d5)e3=d4
else{d4=j5.a[1]
e3=d4
d5=e0}h0=typeof e3=="string"
if(h0){if(d5)e3=d4
else{d4=j5.a[1]
e3=d4
d5=e0}A.E(e3)
f9=j5.a
g9=f9[9]
h2=A.o(g9)
if(h2){A.j(g9)
h1=f9[8]
h4=A.o(h1)
if(h4){A.j(h1)
h3=f9[7]
h6=typeof h3=="number"
if(h6){A.R(h3)
h5=f9[3]
if(typeof h5=="number"){A.R(h5)
if(f2)g0=f1
else{f1=f9[11]
g0=f1
f2=i7}if(A.o(g0)){if(f2)g0=f1
else{f1=f9[11]
g0=f1
f2=i7}A.j(g0)
if(f4)g3=f3
else{f3=f9[4]
g3=f3
f4=i8}if(A.o(g3)){if(f4)g3=f3
else{f3=f9[4]
g3=f3
f4=i8}A.j(g3)
if(f6)g4=f5
else{f5=f9[10]
g4=f5
f6=i9}if(A.o(g4)){if(f6)g4=f5
else{f5=f9[10]
g4=f5
f6=i9}A.j(g4)
if(f8)b9=f7
else{f7=f9[5]
b9=f7
f8=j0}b9=A.bg(b9)
if(b9){if(f8)f9=f7
else{f7=f9[5]
f9=f7
f8=j0}A.az(f9)
i4=f9}i3=g4}c=g3}d=g0}i2=h5}i1=h3}i0=h1}h9=g9}s=e3}h8=c1}h7=c0}}}if(b9){j3.cy.$13$cancelSlot$cancelToken$contentKey$entryKey$frameStep$height$poster$reqId$startFrame$stripCount$stripStart$totalFrames$width(-1,0,s,h8,i2,c,i4,h7,i1,i0,h9,i3,d)
break A}if(t.cY.b(j5)){e0=!0
i5=!0
i6=!0
i7=!0
i8=!0
i9=!0
j0=!0
j1=!0
j2=!0
if(c2)b9=c7
else{c7=A.z()
b9=c7
c2=!0}if(6===b9){if(g1)b9=e6
else{e6=A.z()
b9=e6
g1=i5}if(A.o(b9)){if(g1)b9=e6
else{e6=A.z()
b9=e6
g1=i5}A.j(b9)
if(e8)b9=e7
else{e7=A.z()
b9=e7
e8=i6}if(typeof b9=="string"){if(e8)b9=e7
else{e7=A.z()
b9=e7
e8=i6}A.E(b9)
if(d5)b9=d4
else{d4=A.z()
b9=d4
d5=e0}if(typeof b9=="string"){if(d5)b9=d4
else{d4=A.z()
b9=d4
d5=e0}A.E(b9)
if(h0)b9=g9
else{g9=A.z()
b9=g9
h0=!0}if(A.o(b9)){A.j(h0?g9:A.z())
if(h2)b9=h1
else{h1=A.z()
b9=h1
h2=!0}if(A.o(b9)){A.j(h2?h1:A.z())
if(h4)b9=h3
else{h3=A.z()
b9=h3
h4=j1}if(typeof b9=="number"){if(h4)b9=h3
else{h3=A.z()
b9=h3
h4=j1}A.R(b9)
if(h6)b9=h5
else{h5=A.z()
b9=h5
h6=j2}if(typeof b9=="number"){if(h6)b9=h5
else{h5=A.z()
b9=h5
h6=j2}A.R(b9)
if(f2)b9=f1
else{f1=A.z()
b9=f1
f2=i7}if(A.o(b9)){if(f2)b9=f1
else{f1=A.z()
b9=f1
f2=i7}A.j(b9)
if(f4)b9=f3
else{f3=A.z()
b9=f3
f4=i8}if(A.o(b9)){if(f4)b9=f3
else{f3=A.z()
b9=f3
f4=i8}A.j(b9)
if(f6)b9=f5
else{f5=A.z()
b9=f5
f6=i9}if(A.o(b9)){if(f6)b9=f5
else{f5=A.z()
b9=f5
f6=i9}A.j(b9)
if(f8)b9=f7
else{f7=A.z()
b9=f7
f8=j0}if(A.bg(b9)){if(f8)b9=f7
else{f7=A.z()
b9=f7
f8=j0}A.az(b9)
A.z()}}}}}}}}}}}}}if(t.mO.b(j5)){i6=!0
if(c2)b9=c7
else{c7=A.z()
b9=c7
c2=!0}if(8===b9){if(g1)b9=e6
else{e6=A.z()
b9=e6
g1=!0}if(A.o(b9)){A.j(g1?e6:A.z())
if(e8)b9=e7
else{e7=A.z()
b9=e7
e8=i6}if(typeof b9=="string"){if(e8)b9=e7
else{e7=A.z()
b9=e7
e8=i6}A.E(b9)
if(d5)b9=d4
else{d4=A.z()
b9=d4
d5=!0}if(typeof b9=="string"){A.E(d5?d4:A.z())
if(f0)b9=e9
else{e9=A.z()
b9=e9
f0=!0}if(A.o(b9)){A.j(f0?e9:A.z())
if(h4)b9=h3
else{h3=A.z()
b9=h3
h4=!0}if(typeof b9=="number"){A.R(h4?h3:A.z())
if(h6)b9=h5
else{h5=A.z()
b9=h5
h6=!0}if(typeof b9=="number"){A.R(h6?h5:A.z())
if(f2)b9=f1
else{f1=A.z()
b9=f1
f2=!0}if(A.o(b9)){A.j(f2?f1:A.z())
if(f4)b9=f3
else{f3=A.z()
b9=f3
f4=!0}if(A.o(b9)){A.j(f4?f3:A.z())
if(f6)b9=f5
else{f5=A.z()
b9=f5
f6=!0}if(A.o(b9)){A.j(f6?f5:A.z())
if(f8)b9=f7
else{f7=A.z()
b9=f7
f8=!0}if(A.bg(b9)){A.az(f8?f7:A.z())
A.z()}}}}}}}}}}}}h8=j4
b9=!1
if(t.nH.b(j5)){if(c2)c0=c7
else{c7=A.z()
c0=c7
c2=!0}if(3===c0){if(e8)b9=e7
else{e7=A.z()
b9=e7
e8=!0}b9=typeof b9=="string"
if(b9)h8=A.E(e8?e7:A.z())}}if(b9){b9=j3.b
b9.kh(h8)
b9.ko(h8)
for(c0=j3.d,c0=new A.ab(c0,c0.r,c0.e,A.m(c0).i("ab<2>"));c0.u();)c0.d.H(0,h8)
j3.w.ae(new A.dv(2,h8,b9.at))
break A}if(t.nt.b(j5))b9=4===(c2?c7:j5.a)
else b9=!1
if(b9){b9=j3.a
b9.a=b9.b=null
c0=j3.b
c0.ho()
c0.dX()
c0.ev()
j3.c.n(0)
j3.d.n(0)
j3.e.n(0)
j3.y.n(0)
c1=j3.f
c1.hL()
c1.em(!0)
c1=j3.cx
c1.c=0
if(c1.b.length>131072)c1.b=new Uint8Array(131072)
b9.f=0
c1=j3.r
if(c1.gt().length>65536)c1.aN(65536,0)
b9.c=new Uint32Array(0)
j3.w.ae(new A.dv(2,"",c0.at))}}},
$S:78}
A.kT.prototype={
$8$bytes$entryDiskBytes$fpHi$fpLo$geometryCopyBytes$kernelCalls$renderMicros$vectorRendered(a,b,c,d,e,f,g,h){var s=this,r=new Uint8Array(A.by(a)),q=s.c.at,p=s.a
s.b.ae(new A.eV([0,b,p.b,c,d,e,f,r,g,p.c,s.d,h,q]))
s.e.$1(s.f)
s.r.$4$poster(p.a,p.b,p.e,p.d)},
$S:79}
A.bs.prototype={}
A.ip.prototype={
hw(a,b,c,d,e,f,g){var s,r=!0
if(g.gT(0)){s=a.f
if(s!==0)if(s<=1024){r=a.r
r=r===0||r>128}}if(r)return!1
r=this.f
if(r==null)r=this.f=new A.bE(new Float64Array(256))
r.b7(a.f*4)
g.dZ(a.r*2)
for(;;)return!1}}
A.i3.prototype={
bn(a,b){var s,r=this.at
if(!(a>=0&&a<r.length))return A.a(r,a)
s=r[a]
if(s==null){s=A.i([],t.t)
B.a.j(r,a,s)
r=s}else r=s
B.a.k(r,b)},
iG(a){var s,r,q=this,p=q.a,o=p.length
if(o>=a)return
for(s=o;s<a;)s*=2
r=new Float64Array(s)
B.h.v(r,0,o,p)
q.a=r
p=new Float64Array(s)
r=q.b
B.h.v(p,0,r.length,r)
q.b=p
p=new Float64Array(s)
r=q.c
B.h.v(p,0,r.length,r)
q.c=p
p=new Float64Array(s)
r=q.d
B.h.v(p,0,r.length,r)
q.d=p
p=new Float64Array(s)
r=q.e
B.h.v(p,0,r.length,r)
q.e=p
p=new Float64Array(s)
r=q.f
B.h.v(p,0,r.length,r)
q.f=p
p=new Uint16Array(s)
r=q.r
B.S.v(p,0,r.length,r)
q.r=p
p=new Uint16Array(s)
r=q.w
B.S.v(p,0,r.length,r)
q.w=p
q.Q=new Int32Array(s)
q.as=new Float64Array(s)
p=new Int8Array(s)
r=q.x
B.aN.v(p,0,r.length,r)
q.x=p
p=new Uint8Array(s)
r=q.y
B.o.v(p,0,r.length,r)
q.y=p},
a_(){var s,r,q,p,o=this
B.a.n(o.z)
s=o.ax
if(s.length>2048)o.ax=o.ay=o.ch=new Float64Array(0)
s=o.CW
if(s.length>8192){o.CW=new Int32Array(0)
o.cx=new Int32Array(0)
o.cy=new Int32Array(0)}B.a.n(o.db)
B.a.n(o.dx)
B.a.n(o.dy)
B.a.n(o.fr)
B.a.n(o.fx)
B.a.n(o.fy)
B.a.n(o.go)
B.a.n(o.id)
B.a.n(o.k1)
B.a.n(o.k2)
B.a.n(o.k3)
B.a.n(o.k4)
B.a.n(o.ok)
B.a.n(o.p1)
B.a.n(o.p2)
s=o.a
if(s.length>2048){o.a=new Float64Array(256)
o.b=new Float64Array(256)
o.c=new Float64Array(256)
o.d=new Float64Array(256)
o.e=new Float64Array(256)
o.f=new Float64Array(256)
o.r=new Uint16Array(256)
o.w=new Uint16Array(256)
o.Q=new Int32Array(256)
o.as=new Float64Array(256)
o.x=new Int8Array(256)
o.y=new Uint8Array(256)
B.a.n(o.at)}else for(s=o.at,r=s.length,q=0;q<s.length;s.length===r||(0,A.a9)(s),++q){p=s[q]
if(p!=null)B.a.n(p)}}}
A.kq.prototype={
$2(b3,b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2
for(s=this.a,r=this.b,q=r.z,p=r.at,o=0;o<b3.r;++o){n=b3.c
if(!(o<n.length))return A.a(n,o)
m=n[o]
n=b3.d
if(!(o<n.length))return A.a(n,o)
l=n[o]-m
if(l<3)continue
k=s.b
j=s.a
n=b3.a
if(!(m>=0&&m<n.length))return A.a(n,m)
i=n[m]
n=b3.b
if(!(m<n.length))return A.a(n,m)
h=n[m]
for(g=h,f=i,e=0,d=1;d<=l;++d){c=d===l
if(c)b=i
else{n=b3.a
a=m+d
if(!(a<n.length))return A.a(n,a)
b=n[a]}if(c)a0=h
else{n=b3.b
a=m+d
if(!(a<n.length))return A.a(n,a)
a0=n[a]}a1=b-f
a2=a0-g
if(a1*a1+a2*a2<=1e-14)continue
n=s.b
if(n>=8192)return!1
r.iG(n+1)
if(!(f<b))a3=f===b&&g<a0
else a3=!0
n=s.b
a=r.a
a4=r.b
a5=r.c
a6=r.d
a7=r.x
a8=a.$flags|0
a9=a4.$flags|0
b0=a5.$flags|0
b1=a6.$flags|0
b2=a7.$flags|0
if(a3){a8&2&&A.d(a)
if(!(n<a.length))return A.a(a,n)
a[n]=f
a9&2&&A.d(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=g
b0&2&&A.d(a5)
if(!(n<a5.length))return A.a(a5,n)
a5[n]=b
b1&2&&A.d(a6)
if(!(n<a6.length))return A.a(a6,n)
a6[n]=a0
b2&2&&A.d(a7)
if(!(n<a7.length))return A.a(a7,n)
a7[n]=1}else{a8&2&&A.d(a)
if(!(n<a.length))return A.a(a,n)
a[n]=b
a9&2&&A.d(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=a0
b0&2&&A.d(a5)
if(!(n<a5.length))return A.a(a5,n)
a5[n]=f
b1&2&&A.d(a6)
if(!(n<a6.length))return A.a(a6,n)
a6[n]=g
b2&2&&A.d(a7)
if(!(n<a7.length))return A.a(a7,n)
a7[n]=-1}a=r.e
a4=g<a0?g:a0
a.$flags&2&&A.d(a)
if(!(n<a.length))return A.a(a,n)
a[n]=a4
a4=r.f
a=g>a0?g:a0
a4.$flags&2&&A.d(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=a
a=r.r
a4=j+e
a.$flags&2&&A.d(a)
if(!(n<a.length))return A.a(a,n)
a[n]=a4
a=r.w
a.$flags&2&&A.d(a)
if(!(n<a.length))return A.a(a,n)
a[n]=a4+1;++e
a4=r.y
a4.$flags&2&&A.d(a4)
if(!(n<a4.length))return A.a(a4,n)
a4[n]=b4
if(p.length<=n)B.a.k(p,null)
else{n=p[n]
if(n!=null)B.a.n(n)}B.a.k(q,s.b);++s.b
g=a0
f=b}n=s.b
if(n>k){a=r.w;--n
a.$flags&2&&A.d(a)
if(!(n<a.length))return A.a(a,n)
a[n]=j
s.a=s.a+(e+1)}}return!0},
$S:80}
A.kr.prototype={
$2(a,b){var s,r,q,p,o
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
p=B.d.az(q,s[b])
if(p!==0)return p
s=this.b
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
o=B.d.az(q,s[b])
return o!==0?o:B.b.az(a,b)},
$S:10}
A.kt.prototype={
$3(b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4=19349663,a5=B.d.V(b0*399999.99999999994),a6=B.d.V(b1*399999.99999999994),a7=A.lT(a6-1,a4),a8=A.lT(a6,a4),a9=A.lT(a6+1,a4)
for(s=a3.c,r=s.length,q=a3.e,p=q.ax,o=p.length,n=q.ay,m=n.length,l=a3.d,k=l.length,j=a3.b,i=0,h=-1;h<=1;++h){g=a5+h
f=A.ro((g^B.b.P(g,4294967296))>>>0,73856093)&2147483647
if(h===0)i=f^a8
for(e=-1;e<=1;++e){if(e===0)g=a8
else g=e<0?a7:a9
d=f^g
c=(d^d>>>16)&j
for(;;){if(!(c>=0&&c<r))return A.a(s,c)
g=s[c]
if(!(g!==0))break
A:{b=g-1
c=(c+1&j)>>>0
if(!(b>=0&&b<k))return A.a(l,b)
if(l[b]!==d)break A
if(!(b<o))return A.a(p,b)
a=p[b]-b0
if(!(b<m))return A.a(n,b)
a0=n[b]-b1
if(a*a+a0*a0<=6250000000000001e-27){s=q.ch
if(!(b<s.length))return A.a(s,b)
if(b2<s[b]){s.$flags&2&&A.d(s)
s[b]=b2}return b}}}}}p=a3.a
b=p.c
a1=b+1
p.c=a1
p=q.ax
o=p.length
if(b===o){a2=Math.max(16,o*2)
n=new Float64Array(a2)
B.h.v(n,0,o,p)
q.ax=n
p=new Float64Array(a2)
B.h.v(p,0,o,q.ay)
q.ay=p
p=new Float64Array(a2)
B.h.v(p,0,o,q.ch)
q.ch=p}p=q.ax
p.$flags&2&&A.d(p)
if(!(b<p.length))return A.a(p,b)
p[b]=b0
p=q.ay
p.$flags&2&&A.d(p)
if(!(b<p.length))return A.a(p,b)
p[b]=b1
q=q.ch
q.$flags&2&&A.d(q)
if(!(b<q.length))return A.a(q,b)
q[b]=b2
l.$flags&2&&A.d(l)
if(!(b<k))return A.a(l,b)
l[b]=i
c=(i^i>>>16)&j
for(;;){if(!(c>=0&&c<r))return A.a(s,c)
if(!(s[c]!==0))break
c=(c+1&j)>>>0}s.$flags&2&&A.d(s)
s[c]=a1
return b},
$S:82}
A.kp.prototype={
$2(a,b){var s=this,r=s.b,q=s.a,p=q.d,o=s.c+p
r.$flags&2&&A.d(r)
if(!(o<r.length))return A.a(r,o)
r[o]=a
o=s.d
r=s.e+p
o.$flags&2&&A.d(o)
if(!(r<o.length))return A.a(o,r)
o[r]=b
q.d=p+1},
$S:7}
A.ks.prototype={
$2(a,b){var s,r,q,p,o
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
p=B.d.az(q,s[b])
if(p!==0)return p
s=this.b
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
o=B.d.az(q,s[b])
if(o!==0)return o
s=this.c
r=s.length
if(!(a<r))return A.a(s,a)
q=s[a]
if(!(b<r))return A.a(s,b)
return B.d.az(q,s[b])},
$S:10}
A.kv.prototype={
$2(a,b){var s,r,q
A.j(a)
A.j(b)
s=this.a
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
if(!(b>=0&&b<r))return A.a(s,b)
return B.d.az(q,s[b])},
$S:10}
A.bE.prototype={
b7(a){var s=this.a,r=s.length
if(r>=a)return s
while(r<a)r*=2
return this.a=new Float64Array(r)},
a_(){if(this.a.length>4096)this.a=new Float64Array(256)}}
A.b6.prototype={
gT(a){return this.f===0&&this.r===0&&!this.y},
n(a){var s=this
s.x=s.w=s.r=s.f=0
s.y=!1},
a_(){var s=this
s.n(0)
if(s.a.length>8192){s.a=new Float32Array(512)
s.b=new Float32Array(512)}if(s.c.length>512){s.c=new Int32Array(32)
s.d=new Int32Array(32)
s.e=new Uint8Array(32)}},
dV(){var s=this,r=Math.max(1,s.f),q=A.cd(Math.max(1,s.r),r)
B.e.v(q.a,0,s.f,s.a)
B.e.v(q.b,0,s.f,s.b)
B.f.v(q.c,0,s.r,s.c)
B.f.v(q.d,0,s.r,s.d)
B.o.v(q.e,0,s.r,s.e)
q.f=s.f
q.r=s.r
r=$.mS
$.mS=r+1
q.w=r
return q},
km(a){if(this.a.length<a)this.fb(a)},
fb(a){var s,r,q=this,p=q.a,o=Math.max(1,p.length*2)
while(o<a)o*=2
s=new Float32Array(o)
B.e.v(s,0,q.f,p)
r=new Float32Array(o)
B.e.v(r,0,q.f,q.b)
q.a=s
q.b=r},
iZ(){return this.fb(0)},
dZ(a){if(this.c.length<a)this.fa(a)},
fa(a){var s,r,q=this,p=q.c,o=Math.max(1,p.length*2)
while(o<a)o*=2
s=q.y
r=q.r
if(s)++r
s=new Int32Array(o)
B.f.v(s,0,r,p)
q.c=s
p=new Int32Array(o)
B.f.v(p,0,q.r,q.d)
q.d=p
p=new Uint8Array(o)
B.o.v(p,0,r,q.e)
q.e=p},
iY(){return this.fa(0)},
ag(a){var s,r,q,p=this
if(p.y)p.ab()
if(p.r===p.c.length)p.iY()
p.y=!0
s=p.f
p.x=s
r=p.c
q=p.r
r.$flags&2&&A.d(r)
if(!(q<r.length))return A.a(r,q)
r[q]=s
s=p.e
r=a?1:0
s.$flags&2&&A.d(s)
if(!(q<s.length))return A.a(s,q)
s[q]=r},
A(a,b){var s,r,q,p,o=this
if(!(isFinite(a)&&isFinite(b)))return
s=o.f
if(s>o.x){r=o.a
q=s-1
if(!(q>=0&&q<r.length))return A.a(r,q)
p=r[q]
r=o.b
if(!(q<r.length))return A.a(r,q)
if(Math.abs(a-p)+Math.abs(b-r[q])<1e-7)return}if(s===o.a.length)o.iZ()
s=o.a
r=o.f
s.$flags&2&&A.d(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=a
s=o.b
s.$flags&2&&A.d(s)
if(!(r<s.length))return A.a(s,r)
s[r]=b
o.f=r+1},
dQ(b9,c0,c1,c2,c3,c4,c5,c6,c7,c8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this
if(c7>0&&c8===0){s=b9-2*c1+c3
r=c0-2*c2+c4
q=c1-2*c3+c5
p=c2-2*c4+c6
o=s*s+r*r
n=q*q+p*p
m=o>n?o:n
l=m*(0.5625/c7)
if(isFinite(l)&&l<=16777216){if(l<=1){if(isFinite(c5)&&isFinite(c6))b8.A(c5,c6)
return}k=B.d.I(Math.sqrt(Math.sqrt(l)))+1
if(k<2)k=2
if(k>64)k=64
j=q-s
i=p-r
h=3*s
g=3*r
f=3*(c1-b9)
e=3*(c2-c0)
d=1/k
for(c=1;c<k;++c){b=c*d
b8.A(((j*b+h)*b+f)*b+b9,((i*b+g)*b+e)*b+c0)}if(isFinite(c5)&&isFinite(c6))b8.A(c5,c6)
return}}if(c8>=10){if(isFinite(c5)&&isFinite(c6))b8.A(c5,c6)
return}a=3*c1-(2*b9+c5)
a0=3*c2-(2*c0+c6)
a1=3*c3-(b9+2*c5)
a2=3*c4-(c0+2*c6)
a3=a*a+a0*a0
a4=a1*a1+a2*a2
if(!(isFinite(a3)&&isFinite(a4))){if(isFinite(c5)&&isFinite(c6))b8.A(c5,c6)
return}if(a3*0.0625<=c7&&a4*0.0625<=c7){b8.A(c5,c6)
return}a5=(b9+c1)*0.5
a6=(c0+c2)*0.5
a7=(c1+c3)*0.5
a8=(c2+c4)*0.5
a9=(c3+c5)*0.5
b0=(c4+c6)*0.5
b1=(a5+a7)*0.5
b2=(a6+a8)*0.5
b3=(a7+a9)*0.5
b4=(a8+b0)*0.5
b5=(b1+b3)*0.5
b6=(b2+b4)*0.5
b7=c8+1
b8.dQ(b9,c0,a5,a6,b1,b2,b5,b6,c7,b7)
b8.dQ(b5,b6,b3,b4,a9,b0,c5,c6,c7,b7)},
a6(a,b,c,d,e,f,g,h,i){return this.dQ(a,b,c,d,e,f,g,h,i,0)},
ab(){var s,r,q,p,o,n,m,l,k,j,i=this
if(!i.y)return
s=i.y=!1
r=i.f
q=i.e
p=i.r
if(!(p<q.length))return A.a(q,p)
if(q[p]===1?r-i.x>1:s){s=i.a
q=i.x
o=s.length
if(!(q>=0&&q<o))return A.a(s,q)
n=s[q]
m=i.b
l=m.length
if(!(q<l))return A.a(m,q)
k=m[q]
q=r-1
if(!(q>=0&&q<o))return A.a(s,q)
j=s[q]
if(!(q<l))return A.a(m,q)
if(Math.abs(j-n)+Math.abs(m[q]-k)<1e-7){i.f=q
r=q}}if(r<=i.x)return
s=i.d
s.$flags&2&&A.d(s)
if(!(p<s.length))return A.a(s,p)
s[p]=r
i.r=p+1},
aF(a6,a7,a8,a9,b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=a6.r
if(a5===0||a6.f===0)return
a4.km(a4.f+a6.f)
a4.dZ(a4.r+a5)
s=a4.a
r=a4.b
q=a6.a
p=a6.b
o=a6.c
n=a6.d
m=a6.e
l=a8===0&&a9===0
k=l&&a7===1&&b0===1&&b1===0&&b2===0
for(j=m.length,i=o.length,h=n.length,g=q.length,f=p.length,e=s.length,d=r.length,c=0;c<a5;++c){if(!(c<i))return A.a(o,c)
b=o[c]
if(!(c<h))return A.a(n,c)
a=n[c]
a0=a-b
if(a0<=0)continue
if(!(c<j))return A.a(m,c)
a4.ag(m[c]===1)
a1=a4.f
if(k){a2=a1+a0
B.e.R(s,a1,a2,q,b)
B.e.R(r,a1,a2,p,b)
a1=a2}else{a3=!1
if(b>=0)if(a<=g)if(a<=f)if(a1>=0){a3=a1+a0
a3=a3<=e&&a3<=d}if(a3){if(l)A.px(q,p,s,r,b,a,a1,a7,b0,b1,b2)
else A.pw(q,p,s,r,b,a,a1,a7,a8,a9,b0,b1,b2)
a1+=a0}}a4.f=a1
a4.ab()}}}
A.kJ.prototype={
$0(){$.m6=null},
$S:5}
A.cI.prototype={
bM(a){var s=$.q!=null
if(s)this.b=A.c0(a*4)
else this.c=new Int32Array(a)},
gt(){var s,r=this
if(r.d)s=$.cx()
else{s=r.b
if(s!=null)s=A.ee(t.a.a(A.G($.q.memory).buffer),s,r.a)
else{s=r.c
s.toString}}return s},
aN(a,b){var s,r,q,p,o,n,m=this
if(m.d)throw A.b(A.as("NativeSpansBuffer has been disposed"))
q=m.b
if(q!=null){s=A.c0(a*4)
try{r=A.ee(t.a.a(A.G($.q.memory).buffer),s,a)
if(b>0)B.f.v(r,0,b,m.gt())
q=$.q
q.toString
p=m.b
p.toString
q.free(p)
m.b=s
m.a=a}catch(o){$.q.free(s)
throw o}}else{n=new Int32Array(a)
if(b>0){q=m.c
q.toString
B.f.v(n,0,b,q)}m.c=n
m.a=a}},
a2(){var s,r=this
if(r.d)return
r.d=!0
s=r.b
if(s!=null){$.q.free(s)
r.b=null}r.c=$.cx()
r.a=0}}
A.bq.prototype={
gt(){var s,r=this
if(r.e)s=$.hw()
else{s=r.c
if(s!=null)s=A.lz(t.a.a(A.G($.q.memory).buffer),s,r.b)
else{s=r.d
s.toString}}return s},
i_(a,b,c){var s,r,q,p,o,n=this
if(n.e)throw A.b(A.as("NativePixelBuffer has been disposed"))
s=b+c
A.b7(b,s,n.b)
r=n.c
if(r!=null)return new A.bq(!1,c,r+b*4,null)
q=n.d
p=q.BYTES_PER_ELEMENT
o=(A.b7(b,s,B.b.a4(q.byteLength,p))-b)*p
if(B.b.aj(o,4)!==0)A.k(A.a0(u.i,null))
return new A.bq(!1,c,null,J.mu(B.k.gb6(q),q.byteOffset+b*p,B.b.P(o,4)))},
aN(a,b){var s,r,q,p,o,n,m=this
if(m.e)throw A.b(A.as("NativePixelBuffer has been disposed"))
if(!m.a)throw A.b(A.as("Cannot resize a borrowed pixel buffer"))
q=m.c
if(q!=null){s=A.c0(a*4)
try{r=A.lz(t.a.a(A.G($.q.memory).buffer),s,a)
if(b>0)B.k.v(r,0,b,m.gt())
q=$.q
q.toString
p=m.c
p.toString
q.free(p)
m.c=s
m.b=a}catch(o){$.q.free(s)
throw o}}else{n=new Uint32Array(a)
if(b>0){q=m.d
q.toString
B.k.v(n,0,b,q)}m.d=n
m.b=a}},
a2(){var s,r,q=this
if(q.e)return
q.e=!0
if(q.a&&q.c!=null){s=$.q
s.toString
r=q.c
r.toString
s.free(r)
q.c=null}q.d=$.hw()
q.b=0}}
A.hU.prototype={
h4(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
for(m=c.length,l=d.length,k=0;k<f;++k){if(!(k<m))return A.a(c,k)
j=c[k]
if(!(k<l))return A.a(d,k)
i=d[k]
if(j<0||i<j||i>e)return!1}++g.f
$.dI=$.dI+(e*8+f*8)
m=g.c
if(e>m){if(m>0){$.q.free(g.r)
$.q.free(g.w)
g.c=g.w=g.r=0}s=e*2
r=A.c0(s*4)
q=null
try{q=A.c0(s*4)}catch(h){$.q.free(r)
throw h}g.r=r
g.w=q
g.c=s}m=g.d
if(f>m){if(m>0){$.q.free(g.x)
$.q.free(g.y)
g.d=g.y=g.x=0}p=f*2
o=A.c0(p*4)
n=null
try{n=A.c0(p*4)}catch(h){$.q.free(o)
throw h}g.x=o
g.y=n
g.d=p}m=t.a
B.e.v(A.hX(m.a(A.G($.q.memory).buffer),g.r,g.c),0,e,a)
B.e.v(A.hX(m.a(A.G($.q.memory).buffer),g.w,g.c),0,e,b)
B.f.v(A.ee(m.a(A.G($.q.memory).buffer),g.x,g.d),0,f,c)
B.f.v(A.ee(m.a(A.G($.q.memory).buffer),g.y,g.d),0,f,d)
return!0},
kP(a,b,c,d,e,f,g,h,i,j,k,l){var s,r,q,p,o=this
if(e<2||f<=0||e>a.length||e>b.length||f>c.length||f>d.length||h<0||i<0||h>=j||i>=k||j>65535||k>65535||l.b==null)return-2
s=(j-h)*(k-i)
if(s>262144)return-2
if(s>o.e)o.e=s
if(!o.h4(a,b,c,d,e,f))return-2
r=new A.hW(o,f,h,i,j,k,g,l)
q=r.$0()
while(q===-1){p=l.a
l.aN(p<32?32:p*2,0)
q=r.$0()}return q},
kQ(a,b,c,d,e,f,g,h,i,j,k,l,m,n,a0,a1,a2){var s,r,q,p=this,o=!0
if(e>=2)if(f>0)if(e<=a.length)if(e<=b.length)if(f<=c.length)if(f<=d.length)if(h>=0)if(i>=0)if(h<j)if(i<k)if(j<=65535)if(k<=65535)o=l!=null&&l.b==null||m.c==null||a1<=0||a2===0
if(o)return-2
s=(j-h)*(k-i)
if(s>262144)return-2
if(s>p.e)p.e=s
if(!p.h4(a,b,c,d,e,f))return-2
r=new A.hV(p,f,h,i,j,k,g,l,m,n,a0,a1,a2)
q=r.$0()
for(;;){if(!(l!=null&&q===-1))break
o=l.a
l.aN(o<32?32:o*2,0)
q=r.$0()}return q},
dR(a,b,c,d,e,f,g,h,i,j,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k=this
if(b<=0||b>128||b>(a.length/6|0)||a1<0||a2<0||a1>=a3||a2>=a4||a3>65535||a4>65535||a5.c==null||a8<=0||a9===0)return-2
s=(a3-a1)*(a4-a2)
if(s>262144)return-2
if(s>k.e)k.e=s
r=b*6
q=k.Q
if(r>q){q=k.z
if(q!==0){$.q.free(q)
k.Q=k.z=0}p=r<96?96:r*2
k.z=A.c0(p*4)
k.Q=p
q=p}B.e.v(A.hX(t.a.a(A.G($.q.memory).buffer),k.z,q),0,r,a)
$.dI=$.dI+r*4
$.ae=$.ae+1
q=$.q
q.toString
o=k.z
n=c?1:0
m=a0?1:0
l=a5.c
l.toString
return A.cs(q,"fl_bezier_fill_solid",[k.a,o,b,n,d,e,f,g,h,i,j,m,a1,a2,a3,a4,l,a5.b,a6,a7,a8,a9],t.S)},
kV(){if($.ea!==this){this.a2()
return}var s=$.di-1
$.di=s
if(s>0)return
$.di=0
$.ea=null
this.a2()},
a2(){var s,r=this
if(r.as)return
r.as=!0
if($.ea===r){$.ea=null
$.di=0}s=r.a
if(s!==0)$.q.fl_dense_free(s)
$.q.free(r.b)
if(r.c>0){$.q.free(r.r)
$.q.free(r.w)
r.w=r.r=r.c=0}if(r.d>0){$.q.free(r.x)
$.q.free(r.y)
r.y=r.x=r.d=0}s=r.z
if(s>0){$.q.free(s)
r.Q=r.z=0}}}
A.hW.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j=this
$.ae=$.ae+1
s=$.q
s.toString
r=j.a
q=r.r
p=r.w
o=r.x
n=r.y
m=j.r?1:0
l=j.w
k=l.b
k.toString
return A.cs(s,"fl_dense_raster",[r.a,q,p,o,n,j.b,j.c,j.d,j.e,j.f,m,k,B.b.P(l.a,2),r.b],t.S)},
$S:1}
A.hV.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i,h=this
$.ae=$.ae+1
s=$.q
s.toString
r=h.a
q=r.r
p=r.w
o=r.x
n=r.y
m=h.r?1:0
l=h.w
k=l==null
j=k?null:l.b
if(j==null)j=0
l=k?0:B.b.P(l.a,2)
k=h.x
i=k.c
i.toString
return A.cs(s,"fl_dense_raster_solid",[r.a,q,p,o,n,h.b,h.c,h.d,h.e,h.f,m,j,l,r.b,i,k.b,h.y,h.z,h.Q,h.as],t.S)},
$S:1}
A.kA.prototype={
$4(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(f.b)return a
s=b+f.c
r=s+1
q=f.a
p=q.b
o=s>=p&&s<q.a
n=r>=p&&r<q.a
q=c!=null
if(q&&o){p=f.d
m=c+s
if(!(m>=0&&m<p.length))return A.a(p,m)
l=p[m]>>>24}else l=0
if(q&&n){q=f.d
p=c+r
if(!(p>=0&&p<q.length))return A.a(q,p)
k=q[p]>>>24}else k=0
q=d!=null
if(q&&o){p=f.d
m=d+s
if(!(m>=0&&m<p.length))return A.a(p,m)
j=p[m]>>>24}else j=0
if(q&&n){q=f.d
p=d+r
if(!(p>=0&&p<q.length))return A.a(q,p)
i=q[p]>>>24}else i=0
if((l&k&j&i)>>>0===255)q=255
else{q=f.e
p=256-q
m=f.f
m=(l*p+k*q)*(256-m)+(j*p+i*q)*m+32768>>>16
q=m}h=255-q
if(h===0)return a
q=f.r
p=q.$1(f.w*h)
if(typeof p!=="number")return A.P(p)
p=q.$1((a>>>16&255)*(255-p))
if(typeof p!=="number")return p.bj()
m=q.$1(f.x*h)
if(typeof m!=="number")return A.P(m)
m=q.$1((a>>>8&255)*(255-m))
if(typeof m!=="number")return m.bj()
g=q.$1(f.y*h)
if(typeof g!=="number")return A.P(g)
g=q.$1((a&255)*(255-g))
if(typeof g!=="number")return A.P(g)
return(a&4278190080|p<<16|m<<8|g)>>>0},
$S:83}
A.aT.prototype={
n(a){var s=this
s.b=0
s.d=s.c=2147483647
s.f=s.e=0},
bm(a){var s=this,r=[s.a,s.b,s.c,s.d,s.e,s.f],q=r[0],p=r[1],o=r[2],n=r[3],m=r[4],l=r[5]
s.a=a.a
a.a=q
s.b=a.b
a.b=p
s.c=a.c
a.c=o
s.d=a.d
a.d=n
s.e=a.e
a.e=m
s.f=a.f
a.f=l},
a_(){this.n(0)
if(this.a.gt().length>32768)this.a.aN(2048,0)},
iX(){var s=this.a
s.aN(Math.max(2,s.gt().length*2),this.b*2)},
kb(){var s,r=this,q=Math.max(1,r.b)*2,p=new A.cI(q)
p.bM(q)
q=new A.aT(p)
s=r.b*2
if(p.gt().length<s)p.aN(s,0)
B.f.v(p.gt(),0,s,r.a.gt())
q.b=r.b
q.c=r.c
q.d=r.d
q.e=r.e
q.f=r.f
return q},
bV(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(c<=0||d<=0)return!1
s=(d>256?256:d)-1
r=f.a.gt()
q=f.b
if(q>0){p=(q-1)*2
o=r.length
if(!(p>=0&&p<o))return A.a(r,p)
n=r[p]
if((n>>>16&65535)===a){m=p+1
if(!(m<o))return A.a(r,m)
l=r[m]
if((l&255)===s){k=l>>>8
if((n&65535)+k===b){r.$flags&2&&A.d(r)
r[m]=(k+c<<8|s)>>>0
j=b+c
if(j>f.e)f.e=j
return!1}}}}i=q*2
h=i+2>r.length
if(h)f.iX()
g=f.a.gt()
g.$flags&2&&A.d(g)
q=g.length
if(!(i>=0&&i<q))return A.a(g,i)
g[i]=(a<<16|b&65535)>>>0
o=i+1
if(!(o<q))return A.a(g,o)
g[o]=(c<<8|s)>>>0;++f.b
if(b<f.c)f.c=b
q=b+c
if(q>f.e)f.e=q
if(a<f.d)f.d=a
q=a+1
if(q>f.f)f.f=q
return h},
hW(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=2147483647,a2=-2147483647
if(a3<=0){a0.n(0)
return}if(a3>=256)return
s=a0.a.gt()
for(r=a0.b*2,q=s.$flags|0,p=s.length,o=a2,n=o,m=a1,l=m,k=0,j=0;j<r;j+=2){i=j+1
if(!(i<p))return A.a(s,i)
h=s[i]
g=B.b.K(((h&255)+1)*a3+128,8)
if(g===0)continue
if(!(j<p))return A.a(s,j)
f=s[j]
e=f&65535
d=f>>>16&65535
if(e<l)l=e
c=e+(h>>>8)
if(c>n)n=c
if(d<m)m=d
b=d+1
if(b>o)o=b
a=k+1
q&2&&A.d(s)
if(!(k<p))return A.a(s,k)
s[k]=f
k=a+1
s.$flags&2&&A.d(s)
if(!(a<p))return A.a(s,a)
s[a]=(h&4294967040|g-1)>>>0}a0.b=B.b.P(k,2)
a0.c=l
a0.d=m
a0.e=n
a0.f=o}}
A.hI.prototype={
eI(){var s,r,q,p=this
if(p.at&&!B.f.gT(p.b)){s=Math.max(0,p.ax)
r=p.b
q=Math.min(r.length,p.ay+1)
if(q>s)B.f.aw(r,s,q,-1)}p.at=!1
p.ax=0
p.ay=-1},
kR(a,b,c,d,e,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
c.n(0)
if(d>=a0||e>=a1||a.r===0)return
if(d<0)d=0
if(e<0)e=0
if(a0>65535)a0=65535
if(a1>65535)a1=65535
s=f.b.length
r=s===0
if(r||a1>s){s=r?f.a:s*2
q=Math.max(a1,s)
s=new Int32Array(q)
B.f.aw(s,0,q,-1)
f.b=s
f.at=!1
f.ax=0
f.ay=-1}else f.eI()
if(f.c.length===0){f.c=new Int32Array(8192)
f.d=new Int32Array(8192)
f.e=new Int32Array(8192)
f.f=new Int32Array(8192)}f.cy=d
f.db=e
f.dx=a0
f.dy=a1
f.fr=d*256
f.fx=e*256
f.fy=a0*256
f.go=a1*256
f.id=a1
s=e-1
f.k1=s
f.ax=a1
f.ay=s
f.at=!1
f.r=0
f.p3=!1
p=f.k3=f.k2=0
o=a.a
n=a.b
for(s=o.length,r=n.length;p<a.r;++p){m=a.c
if(!(p<m.length))return A.a(m,p)
l=m[p]
m=a.d
if(!(p<m.length))return A.a(m,p)
k=m[p]
if(k-l<2)continue
if(!(l>=0&&l<s))return A.a(o,l)
j=o[l]
if(!(l<r))return A.a(n,l)
i=n[l]
f.dh()
f.k2=A.e0(j)
f.k3=A.e0(i)
for(h=l+1;h<k;++h){if(!(h<s))return A.a(o,h)
m=o[h]
if(!(h<r))return A.a(n,h)
g=n[h]
f.fN(A.e0(m),A.e0(g))}f.fN(A.e0(j),A.e0(i))}f.i6(b,c)},
kS(a,b,c,d,e,f,g,h,i,j,k){if(k===0||c>=e||d>=f||a.r===0)return!0
return!1},
dh(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
if(!d.p3)return
d.p3=!1
s=d.p1
r=d.p2
q=s===0
if(q&&r===0)return
p=d.ok
if(p<d.db||p>=d.dy)return
o=d.k4
n=d.cy
if(o<n){if(q)return
o=n
m=0}else{if(o>=d.dx)return
m=r}if(p<d.id)d.id=p
if(p>d.k1)d.k1=p
if(p<d.ax)d.ax=p
if(p>d.ay)d.ay=p
d.at=!0
q=d.b
if(!(p>=0&&p<q.length))return A.a(q,p)
l=q[p]
for(q=d.f,k=q.length,j=d.c,i=j.length,h=-1;l!==-1;h=l,l=f){if(!(l>=0&&l<i))return A.a(j,l)
g=j[l]
if(g===o){q=d.d
if(!(l<q.length))return A.a(q,l)
k=q[l]
q.$flags&2&&A.d(q)
q[l]=k+s
k=d.e
if(!(l<k.length))return A.a(k,l)
q=k[l]
k.$flags&2&&A.d(k)
k[l]=q+m
return}if(g>o)break
if(!(l<k))return A.a(q,l)
f=q[l]}q=d.r
if(q===i){e=i*2
k=new Int32Array(e)
B.f.v(k,0,q,j)
d.c=k
q=new Int32Array(e)
B.f.v(q,0,d.r,d.d)
d.d=q
q=new Int32Array(e)
B.f.v(q,0,d.r,d.e)
d.e=q
q=new Int32Array(e)
B.f.v(q,0,d.r,d.f)
d.f=q}q=d.r++
k=d.c
k.$flags&2&&A.d(k)
if(!(q<k.length))return A.a(k,q)
k[q]=o
k=d.d
k.$flags&2&&A.d(k)
if(!(q<k.length))return A.a(k,q)
k[q]=s
k=d.e
k.$flags&2&&A.d(k)
if(!(q<k.length))return A.a(k,q)
k[q]=m
k=d.f
k.$flags&2&&A.d(k)
j=k.length
if(!(q<j))return A.a(k,q)
k[q]=l
if(h===-1){k=d.b
k.$flags&2&&A.d(k)
if(!(p<k.length))return A.a(k,p)
k[p]=q}else{if(!(h>=0&&h<j))return A.a(k,h)
k[h]=q}},
fQ(a,b){var s=this
if(s.p3){if(s.k4===a&&s.ok===b)return
s.dh()}s.k4=a
s.ok=b
s.p2=s.p1=0
s.p3=!0},
b4(a,b,c,d,e){var s,r=this
if(e===0)return
s=r.cy
if(b<s){r.fQ(s,a)
r.p1+=e
return}if(b>=r.dx)return
r.fQ(b,a)
r.p1+=e
r.p2=r.p2+(c+d)*e},
bf(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=e-c
if(f===0||a<g.db||a>=g.dy)return
s=B.b.bH(B.b.K(b,8),32)
r=B.b.bH(B.b.K(d,8),32)
q=s*256
p=r*256
if(s===r){g.b4(a,s,b-q,d-q,f)
return}o=d-b
n=b-q
if(d>b){m=g.cy
if(s<m){if(r<m){g.b4(a,m,0,0,f)
return}l=c+B.b.a4((g.fr-b)*f,o)
g.b4(a,m,0,0,l-c)
s=g.cy
k=l
n=0}else k=c
for(;;){if(!(s<r&&s<g.dx))break
j=s+1
i=c+B.b.a4((j*256-b)*f,o)
g.b4(a,s,n,256,i-k)
k=i
s=j
n=0}if(s<g.dx)g.b4(a,s,n,d-p,e-k)}else{m=g.dx
if(s>=m){if(r>=m)return
l=c+B.b.a4((g.fy-b)*f,o)
s=m-1
k=l
n=256}else k=c
for(;;){if(!(s>r&&s>=g.cy))break
i=c+B.b.a4((s*256-b)*f,o)
g.b4(a,s,n,0,i-k);--s
k=i
n=256}m=g.cy
h=e-k
if(s<m)g.b4(a,m,0,0,h)
else g.b4(a,s,n,d-p,h)}},
fN(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.k2,a=c.k3
c.k2=a0
c.k3=a1
s=a0-b
r=a1-a
if(r===0)return
q=B.b.bH(B.b.K(a,8),32)
p=B.b.bH(B.b.K(a1,8),32)
o=c.db
n=q<o
if(n&&p<o)return
m=c.dy
l=q>=m
if(l&&p>=m)return
if(q===p){k=q*256
c.bf(q,b,a-k,a0,a1-k)
return}if(r>0){if(n){j=c.fx
i=b+B.b.a4((j-a)*s,r)
h=j
q=o}else{h=a
i=b}for(;;){if(!(q<p&&q<c.dy))break
o=q+1
g=o*256
f=b+B.b.a4((g-a)*s,r)
c.bf(q,i,h-q*256,f,256)
h=g
i=f
q=o}if(q<c.dy){n=q*256
c.bf(q,i,h-n,a0,a1-n)}}else{if(l){j=c.go
i=b+B.b.a4((j-a)*s,r)
q=m-1
h=j}else{h=a
i=b}if(q===p){if(q>=o){k=q*256
c.bf(q,i,h-k,a0,a1-k)}return}e=q*256
d=b+B.b.a4((e-a)*s,r)
if(q>=o)c.bf(q,i,h-e,d,0);--q
i=d
for(;;){if(!(q>p&&q>=c.db))break
f=b+B.b.a4((q*256-a)*s,r)
c.bf(q,i,256,f,0);--q
i=f}if(q>=c.db)c.bf(q,i,256,a0,a1-q*256)}},
i6(a,b){var s,r,q,p,o,n,m,l,k,j,i=this
i.dh()
s=i.k1
r=i.id
if(s<r)return
q=Math.max(i.db,r)
p=Math.min(i.dy-1,s)
for(o=q;o<=p;++o){s=i.b
if(!(o>=0&&o<s.length))return A.a(s,o)
n=s[o]
s.$flags&2&&A.d(s)
s[o]=-1
if(n===-1)continue
m=i.cy
for(l=0;n!==-1;){s=i.c
if(!(n>=0&&n<s.length))return A.a(s,n)
k=s[n]
if(k>m&&l!==0){j=A.ll(l*512,a)
if(j>0)b.bV(o,m,k-m,j)}s=i.d
if(!(n<s.length))return A.a(s,n)
l+=s[n]
s=i.e
if(!(n<s.length))return A.a(s,n)
j=A.ll(l*512-s[n],a)
if(j>0)b.bV(o,k,1,j)
m=k+1
s=i.f
if(!(n<s.length))return A.a(s,n)
n=s[n]}if(l!==0&&m<i.dx){j=A.ll(l*512,a)
if(j>0)b.bV(o,m,i.dx-m,j)}}s=i.db-1
i.k1=s
r=i.dy
i.id=r
i.at=!1
i.ay=s
i.ax=r}}
A.ik.prototype={
gbE(){var s=this
if(!s.Q&&s.b){s.Q=!0
s.at=A.pt()}return s.at},
bF(a,b,c,d,e,f,g){var s,r,q,p,o=this,n=o.gbE()
if(n!=null){s=a.f
if(s>4096||a.r>256)o.z=!0
r=n.f
q=n.kP(a.a,a.b,a.c,a.d,s,a.r,b,d,e,f,g,c.a)
o.r=o.r+(n.f-r)
if(q>=0){p=A.ee(t.a.a(A.G($.q.memory).buffer),n.b,4)
c.b=q
s=p.length
if(0>=s)return A.a(p,0)
c.c=p[0]
if(1>=s)return A.a(p,1)
c.d=p[1]
if(2>=s)return A.a(p,2)
c.e=p[2]
if(3>=s)return A.a(p,3)
c.f=p[3]
return}}s=o.ay;(s==null?o.ay=A.mH(o.a):s).kR(a,b,c,d,e,f,g)},
kT(a,b,c,d,e,f,g,a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.gbE()
if(h==null||a4===0)return!1
s=a.f
if(s>4096||a.r>256)i.z=!0
r=h.f
q=a.a
p=a.b
o=a.c
n=a.d
m=a.r
l=c==null
k=h.kQ(q,p,o,n,s,m,b,d,e,f,g,l?null:c.a,a0,a1,a2,a3,a4)
i.r=i.r+(h.f-r)
if(k<0)return!1
if(!l){j=A.ee(t.a.a(A.G($.q.memory).buffer),h.b,4)
c.b=k
s=j.length
if(0>=s)return A.a(j,0)
c.c=j[0]
if(1>=s)return A.a(j,1)
c.d=j[1]
if(2>=s)return A.a(j,2)
c.e=j[2]
if(3>=s)return A.a(j,3)
c.f=j[3]}++i.x
return!0},
kU(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q){if(this.gbE()==null||a.r===0||q===0)return!1
return!1},
dR(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,a0,a1){var s=this.gbE()
if(s==null||a1===0)return!1
if(s.dR(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,a0,a1)<0)return!1;++this.w;++this.x
return!0},
i3(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,a0,a1,a2,a3,a4,a5){var s,r=this,q=!0
if(r.gbE()!=null)if(r.d)if(a4!==0){s=a.f
if(s!==0)if(s<=1024){q=a.r
q=q===0||q>128}}if(q)return!1
q=r.ch
if(q==null)q=r.ch=new A.bE(new Float64Array(256))
q.b7(a.f*4)
a5.n(0)
a5.dZ(a.r*2)
for(;;)return!1}}
A.iv.prototype={
$3(a,b,c){A.ce(this.a,this.b,this.c,b,c,a)},
$S:20}
A.ir.prototype={
$3(a,b,c){var s=this.a,r=this.b
return B.b.L(B.d.V((a*(255-s)+b*(255-r)+r*s*c)/255),0,this.c)},
$S:84}
A.iu.prototype={
$1(a){var s,r,q=this
a+=q.a
s=q.b
if(s<0){r=q.c
a=r+(a-r)*r/(r-s)}s=q.d
if(s>1){r=q.c
a=r+(a-r)*(1-r)/(s-r)}return a},
$S:18}
A.kN.prototype={
hT(a7){var s=0,r=A.ki(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6
var $async$$1=A.kx(function(a8,a9){if(a8===1){o.push(a9)
s=p}for(;;)switch(s){case 0:p=4
b=n.a
s=!b.a?7:9
break
case 7:a=a7.a
a0=J.A(a)
if(A.j(A.R(a0.h(a,0)))!==-1)throw A.b(B.ao)
p=11
s=14
return A.cZ(A.ht(A.G(A.G(v.G.self).fetch(A.E(a0.h(a,1)))),t.m),$async$$1)
case 14:m=a9
s=A.az(m.ok)?15:16
break
case 15:a5=A
a6=A
s=18
return A.cZ(A.ht(A.G(m.arrayBuffer()),t.a),$async$$1)
case 18:s=17
return A.cZ(a5.t5(a6.lA(a9,0,null)),$async$$1)
case 17:case 16:p=4
s=13
break
case 11:p=10
a2=o.pop()
s=13
break
case 10:s=4
break
case 13:A.tl(n.b)
b.a=!0
l=null
k=null
b=$.q
j=A.kC([-2,b!=null])
l=j.a
k=j.b
A.G(v.G.self).postMessage(l,k)
s=8
break
case 9:i=null
s=a7.ghF()?19:20
break
case 19:h=t.Z.a(J.O(a7.a,2))
b=!1
if(h.length>=2){a=h
if(0>=a.length){q=A.a(a,0)
s=1
break}if(a[0]===31){b=h
if(1>=b.length){q=A.a(b,1)
s=1
break}b=b[1]===139}}s=b?21:22
break
case 21:p=24
s=27
return A.cZ(A.hq(h,16777216),$async$$1)
case 27:i=a9
p=4
s=26
break
case 24:p=23
a3=o.pop()
g=A.aB(a3)
i=B.an.ka("!gzip:"+A.K(g))
s=26
break
case 23:s=4
break
case 26:case 22:case 20:n.b.a.k(0,a7.hs(i))
case 8:p=2
s=6
break
case 4:p=3
a4=o.pop()
f=A.aB(a4)
e=null
d=null
c=A.kC([-3,A.K(f)])
e=c.a
d=c.b
A.G(v.G.self).postMessage(e,d)
s=6
break
case 3:s=2
break
case 6:case 1:return A.k7(q,r)
case 2:return A.k6(o.at(-1),r)}})
return A.k8($async$$1,r)},
$1(a){return this.hT(a)},
$S:85}
A.kM.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h
A.G(a)
try{m=t.dM.a(a.data)
s=new A.eF(m)
l=this.a
k=!1
if(l.a)if(s.ghF()){j=t.Z
if(j.a(J.O(s.a,2)).length>=2){i=j.a(J.O(s.a,2))
if(0>=i.length)return A.a(i,0)
if(i[0]===31){j=j.a(J.O(s.a,2))
if(1>=j.length)return A.a(j,1)
j=j[1]===139}else j=k}else j=k
k=j}r=k
if(!l.a||l.b>0||r){++l.b
l.c=l.c.l0(new A.kL(l,this.b,s),t.H)
return}this.c.a.k(0,s.kf())}catch(h){q=A.aB(h)
p=null
o=null
n=A.kC([-3,A.K(q)])
p=n.a
o=n.b
A.G(v.G.self).postMessage(p,o)}},
$S:86}
A.kL.prototype={
$1(a){var s=0,r=A.ki(t.H),q=1,p=[],o=[],n=this
var $async$$1=A.kx(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:q=2
s=5
return A.cZ(n.b.$1(n.c),$async$$1)
case 5:o.push(4)
s=3
break
case 2:o=[1]
case 3:q=1;--n.a.b
s=o.pop()
break
case 4:return A.k7(null,r)
case 1:return A.k6(p.at(-1),r)}})
return A.k8($async$$1,r)},
$S:87}
A.j3.prototype={
ae(a){var s=A.rW(a)
A.G(v.G.self).postMessage(s.a,s.b)}};(function aliases(){var s=J.c6.prototype
s.i5=s.C
s=A.D.prototype
s.eA=s.R})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1,p=hunkHelpers._instance_2u,o=hunkHelpers._instance_1u,n=hunkHelpers._instance_0u
s(J,"r8","pe",24)
r(A,"rl","py",1)
q(A,"rI","q7",4)
q(A,"rJ","q8",4)
q(A,"rK","q9",4)
r(A,"o6","rC",0)
s(A,"rM","rq",12)
r(A,"rL","rp",0)
p(A.Y.prototype,"giv","iw",12)
s(A,"rO","pp",24)
q(A,"th","d_",2)
var m
o(m=A.cS.prototype,"gl1","J",55)
o(m,"gey","bL",56)
o(m,"gkH","kI",57)
n(A.b6.prototype,"gkk","ab",0)
q(A,"tm","aF",60)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.f,null)
q(A.f,[A.lr,J.fv,A.et,J.cz,A.iI,A.l,A.dQ,A.H,A.c4,A.W,A.ij,A.bG,A.e8,A.eC,A.eu,A.dW,A.eE,A.a1,A.N,A.dR,A.cU,A.bM,A.iw,A.i1,A.dX,A.f5,A.hP,A.e7,A.ab,A.e6,A.fy,A.eN,A.dn,A.iJ,A.k1,A.b8,A.h6,A.k_,A.jX,A.fX,A.f9,A.aX,A.h0,A.bV,A.Y,A.fY,A.ew,A.f6,A.fZ,A.eH,A.ci,A.h1,A.bc,A.hf,A.iA,A.ha,A.bW,A.D,A.fo,A.fr,A.k4,A.hl,A.h3,A.fG,A.ev,A.j4,A.bo,A.ai,A.aw,A.hi,A.il,A.bP,A.ft,A.i0,A.fs,A.jM,A.ep,A.cX,A.hd,A.hA,A.hQ,A.dg,A.i7,A.hb,A.cY,A.at,A.cN,A.cQ,A.h_,A.iK,A.e,A.h2,A.jC,A.he,A.bU,A.j5,A.jS,A.j6,A.cS,A.jm,A.jR,A.cj,A.L,A.bf,A.c_,A.eK,A.hc,A.ba,A.ay,A.ax,A.h7,A.h5,A.ap,A.jy,A.M,A.aZ,A.jx,A.iG,A.al,A.hh,A.hg,A.jW,A.aE,A.cc,A.b5,A.ca,A.cb,A.jH,A.e_,A.c5,A.bI,A.bJ,A.dZ,A.dT,A.cE,A.hN,A.F,A.f4,A.eF,A.bs,A.ip,A.i3,A.bE,A.b6,A.cI,A.bq,A.hU,A.aT,A.hI,A.ik,A.j3])
q(J.fv,[J.e3,J.dc,J.e5,J.de,J.df,J.dd,J.cD])
q(J.e5,[J.c6,J.t,A.c8,A.eg])
q(J.c6,[J.fH,J.dm,J.bF])
r(J.fw,A.et)
r(J.hK,J.t)
q(J.dd,[J.e4,J.fx])
q(A.l,[A.ch,A.y,A.cH,A.eB,A.bN,A.eD,A.eM,A.fW,A.dB])
q(A.ch,[A.cA,A.ff])
r(A.eL,A.cA)
r(A.eI,A.ff)
r(A.bB,A.eI)
q(A.H,[A.bC,A.b4,A.h8])
q(A.c4,[A.fn,A.hC,A.fm,A.fS,A.kG,A.kI,A.iD,A.iC,A.k9,A.jv,A.im,A.hS,A.kQ,A.kR,A.ke,A.j0,A.j1,A.iN,A.iL,A.iM,A.iV,A.iW,A.iT,A.iQ,A.iR,A.iZ,A.iY,A.iP,A.j_,A.jd,A.jc,A.ja,A.jj,A.je,A.ji,A.jh,A.jg,A.j7,A.j8,A.j9,A.jZ,A.j2,A.kn,A.jO,A.jD,A.jE,A.jF,A.jG,A.jJ,A.jI,A.hH,A.hG,A.kW,A.kV,A.kY,A.kU,A.kZ,A.l2,A.la,A.l1,A.l8,A.l3,A.l5,A.l4,A.kS,A.kT,A.kt,A.kA,A.iv,A.ir,A.iu,A.kN,A.kM,A.kL])
q(A.fn,[A.hD,A.hE,A.hL,A.kH,A.ka,A.ky,A.jw,A.hR,A.hT,A.jB,A.kf,A.i8,A.i9,A.ia,A.ib,A.ic,A.id,A.ie,A.kl,A.kk,A.iO,A.iS,A.jb,A.jk,A.jl,A.jf,A.jL,A.kg,A.jQ,A.kX,A.lb,A.l0,A.l9,A.l6,A.kq,A.kr,A.kp,A.ks,A.kv])
q(A.W,[A.bp,A.bQ,A.fz,A.fU,A.fN,A.dP,A.h4,A.b2,A.eA,A.fT,A.bO,A.fp])
q(A.fm,[A.kP,A.i4,A.iE,A.iF,A.jY,A.jn,A.jr,A.jq,A.jp,A.jo,A.ju,A.jt,A.js,A.io,A.jV,A.jU,A.iH,A.jK,A.iB,A.ko,A.k3,A.k2,A.ig,A.ih,A.iU,A.iX,A.jP,A.l_,A.l7,A.kJ,A.hW,A.hV])
q(A.y,[A.an,A.dV,A.ag,A.cF,A.aR])
q(A.an,[A.cM,A.au,A.h9])
r(A.dU,A.cH)
r(A.d9,A.bN)
q(A.N,[A.dt,A.ad,A.ck,A.be])
r(A.eS,A.dt)
q(A.ad,[A.eT,A.eU,A.eV,A.cl,A.cn,A.dx,A.eZ,A.f_,A.dy,A.dz,A.dA,A.f0,A.bX,A.f1,A.f2,A.co,A.cp])
q(A.ck,[A.C,A.du,A.eW])
q(A.be,[A.aL,A.eX,A.dv,A.eY,A.cm,A.dw])
r(A.cB,A.dR)
q(A.bM,[A.dS,A.f3])
r(A.T,A.dS)
r(A.el,A.bQ)
q(A.fS,[A.fP,A.d8])
r(A.hk,A.dP)
r(A.Z,A.b4)
r(A.dh,A.c8)
q(A.eg,[A.e9,A.av])
q(A.av,[A.eO,A.eQ])
r(A.eP,A.eO)
r(A.c9,A.eP)
r(A.eR,A.eQ)
r(A.aS,A.eR)
q(A.c9,[A.dj,A.ec])
q(A.aS,[A.fF,A.ed,A.ef,A.eh,A.ei,A.ek,A.bK])
r(A.dC,A.h4)
r(A.eG,A.h0)
r(A.dp,A.f6)
r(A.f8,A.ew)
r(A.dq,A.f8)
r(A.dr,A.eH)
r(A.cO,A.ci)
r(A.bb,A.f3)
r(A.aU,A.bb)
r(A.fA,A.fo)
q(A.fr,[A.hM,A.iz])
q(A.b2,[A.eq,A.fu])
q(A.h3,[A.cW,A.ds,A.dY,A.ar,A.c7,A.bH])
q(A.ba,[A.bY,A.ao,A.aK,A.bd])
r(A.fV,A.bo)
s(A.ff,A.D)
s(A.eO,A.D)
s(A.eP,A.a1)
s(A.eQ,A.D)
s(A.eR,A.a1)
s(A.dp,A.fZ)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{c:"int",h:"double",aA:"num",u:"String",p:"bool",aw:"Null",w:"List",f:"Object",X:"Map",a5:"JSObject"},mangledNames:{},types:["~()","c()","p(I)","p(ax)","~(~())","aw()","~(@)","~(c,c)","p(@)","~(u,u,c{poster!p})","c(c,c)","aw(@)","~(f,b9)","@()","~(h,h)","~(h,h,h,h,h,h,h,h)","p(ap)","b3(@,e,b3?,c,c)","h(h)","~(w<I>)","~(c,c,c)","~(b3,c)","~(c)","c({curFpHi!c,curFpLo!c,curSlotPxOffset!c,isEmpty!p,maxX!c,maxY!c,minX!c,minY!c})","c(@,@)","~(u,@)","~(ax,aT)","~(I,aT)","~(c,@)","F(c{dimensions:c})","aD<~>()","aw(~())","h(u,h)","aw(f,b9)","p()","~(f?,f?)","@(@,u)","F()","I(L)","@(u)","~(I)","c(h,h)","c(c,c,ay?)","c(c,p,h,h,h,h,h,h)","c(c,ay,c)","~(ay,db)","c(c,c,c,c,c)","~(bU,c,p,c,h,h,c,p)","c(c,h,h,h,h,h,h)","c(ap,c)","c(ap)","~(M,c,p,h,h,h,h,h,h,h,c,p)","c(h)","~(e1?)","@(@)","F(F)","I(I)","ax(ax)","p(F)","aw(@,b9)","c(c)","p(f,cN)","p(bJ)","h(aA)","+(c,c,c)(c,+calls,copiedBytes(c,c),c)","p(c,w<nm>)","bS(c)","cg(c)","f(cg,c)","p(al,cY)","p(u,+lastTouch,requiredFrames(c,c))","~(u,dg)","~(c,u)","~({contentKey!u,entryKey!u,frameIndex!c,frameStep!h,height!c,poster!p,reqId!c,startFrame!h,surfaceHandle!c,totalFrames!c,width!c})","~({cancelSlot!c,cancelToken!c,contentKey!u,entryKey!u,frameStep!h,height!c,poster!p,reqId!c,startFrame!h,stripCount!c,stripStart!c,totalFrames!c,width!c})","cg()","p(f,at<b6>)","~(c,+isEmpty,maxX,maxY,minX,minY(p,c,c,c,c))","~(f?)","~({bytes!bS,entryDiskBytes!c,fpHi!c,fpLo!c,geometryCopyBytes!c,kernelCalls!c,renderMicros!c,vectorRendered!p})","p(b6,c)","p(f,at<h>)","c(h,h,h)","c(c,c,c?,c?)","c(c,c,h)","aD<~>(eF)","aw(a5)","aD<~>(~)","p(cj,at<bq>)","p(c,w<cQ>)","w<h>(c)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"1;":a=>b=>b instanceof A.eS&&a.b(b.a),"2;":(a,b)=>c=>c instanceof A.C&&a.b(c.a)&&b.b(c.b),"2;calls,copiedBytes":(a,b)=>c=>c instanceof A.du&&a.b(c.a)&&b.b(c.b),"2;lastTouch,requiredFrames":(a,b)=>c=>c instanceof A.eW&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.aL&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;contentKey,requestId":(a,b,c)=>d=>d instanceof A.eX&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;entryKey,workerRamBytes":(a,b,c)=>d=>d instanceof A.dv&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;message,requestId":(a,b,c)=>d=>d instanceof A.cm&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;requestId,workerRamBytes":(a,b,c)=>d=>d instanceof A.dw&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;fpHi,fpLo,writtenWords":(a,b,c)=>d=>d instanceof A.eY&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;":a=>b=>b instanceof A.cn&&A.aC(a,b.a),"4;bytes,contentKey,options":a=>b=>b instanceof A.eZ&&A.aC(a,b.a),"4;aliased,entryDiskBytes,fpHi,fpLo":a=>b=>b instanceof A.dx&&A.aC(a,b.a),"4;height,width,x,y":a=>b=>b instanceof A.f_&&A.aC(a,b.a),"4;originalRgb,path,property,slot":a=>b=>b instanceof A.dy&&A.aC(a,b.a),"5;":a=>b=>b instanceof A.dz&&A.aC(a,b.a),"5;deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes":a=>b=>b instanceof A.f0&&A.aC(a,b.a),"5;compressedBytes,crc31,entryDiskBytes,fpHi,fpLo":a=>b=>b instanceof A.dA&&A.aC(a,b.a),"5;isEmpty,maxX,maxY,minX,minY":a=>b=>b instanceof A.bX&&A.aC(a,b.a),"6;":a=>b=>b instanceof A.f1&&A.aC(a,b.a),"6;bytes,contentKey,options,sourceId,theme":a=>b=>b instanceof A.f2&&A.aC(a,b.a),"7;compressedCount,frameIndex,presented,renderMicros,requestId,vectorCount":a=>b=>b instanceof A.co&&A.aC(a,b.a),"9;bytes,codec,fpHi,fpLo,maxX,maxY,minX,minY,words":a=>b=>b instanceof A.cp&&A.aC(a,b.a),"10;contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width":a=>b=>b instanceof A.eT&&A.aC(a,b.a),"12;contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width":a=>b=>b instanceof A.eU&&A.aC(a,b.a),"13;entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes":a=>b=>b instanceof A.eV&&A.aC(a,b.a),"24;compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes":a=>b=>b instanceof A.cl&&A.aC(a,b.a)}}
A.qB(v.typeUniverse,JSON.parse('{"bF":"c6","fH":"c6","dm":"c6","tD":"c8","e3":{"p":[],"S":[]},"dc":{"S":[]},"e5":{"a5":[]},"c6":{"a5":[]},"t":{"w":["1"],"y":["1"],"a5":[],"l":["1"]},"fw":{"et":[]},"hK":{"t":["1"],"w":["1"],"y":["1"],"a5":[],"l":["1"]},"cz":{"U":["1"]},"dd":{"h":[],"aA":[],"bD":["aA"]},"e4":{"h":[],"c":[],"aA":[],"bD":["aA"],"S":[]},"fx":{"h":[],"aA":[],"bD":["aA"],"S":[]},"cD":{"u":[],"bD":["u"],"i2":[],"S":[]},"ch":{"l":["2"]},"dQ":{"U":["2"]},"cA":{"ch":["1","2"],"l":["2"],"l.E":"2"},"eL":{"cA":["1","2"],"ch":["1","2"],"y":["2"],"l":["2"],"l.E":"2"},"eI":{"D":["2"],"w":["2"],"ch":["1","2"],"y":["2"],"l":["2"]},"bB":{"eI":["1","2"],"D":["2"],"w":["2"],"ch":["1","2"],"y":["2"],"l":["2"],"D.E":"2","l.E":"2"},"bC":{"H":["3","4"],"X":["3","4"],"H.K":"3","H.V":"4"},"bp":{"W":[]},"y":{"l":["1"]},"an":{"y":["1"],"l":["1"]},"cM":{"an":["1"],"y":["1"],"l":["1"],"an.E":"1","l.E":"1"},"bG":{"U":["1"]},"cH":{"l":["2"],"l.E":"2"},"dU":{"cH":["1","2"],"y":["2"],"l":["2"],"l.E":"2"},"e8":{"U":["2"]},"au":{"an":["2"],"y":["2"],"l":["2"],"an.E":"2","l.E":"2"},"eB":{"l":["1"],"l.E":"1"},"eC":{"U":["1"]},"bN":{"l":["1"],"l.E":"1"},"d9":{"bN":["1"],"y":["1"],"l":["1"],"l.E":"1"},"eu":{"U":["1"]},"dV":{"y":["1"],"l":["1"],"l.E":"1"},"dW":{"U":["1"]},"eD":{"l":["1"],"l.E":"1"},"eE":{"U":["1"]},"eS":{"dt":[],"N":[]},"eT":{"ad":[],"N":[]},"eU":{"ad":[],"N":[]},"eV":{"ad":[],"N":[]},"C":{"ck":[],"N":[]},"cl":{"ad":[],"N":[]},"du":{"ck":[],"N":[]},"eW":{"ck":[],"N":[]},"aL":{"be":[],"N":[]},"eX":{"be":[],"N":[]},"dv":{"be":[],"N":[]},"eY":{"be":[],"N":[]},"cm":{"be":[],"N":[]},"dw":{"be":[],"N":[]},"cn":{"ad":[],"N":[]},"dx":{"ad":[],"N":[]},"eZ":{"ad":[],"N":[]},"f_":{"ad":[],"N":[]},"dy":{"ad":[],"N":[]},"dz":{"ad":[],"N":[]},"dA":{"ad":[],"N":[]},"f0":{"ad":[],"N":[]},"bX":{"ad":[],"N":[]},"f1":{"ad":[],"N":[]},"f2":{"ad":[],"N":[]},"co":{"ad":[],"N":[]},"cp":{"ad":[],"N":[]},"dR":{"X":["1","2"]},"cB":{"dR":["1","2"],"X":["1","2"]},"eM":{"l":["1"],"l.E":"1"},"cU":{"U":["1"]},"dS":{"bM":["1"],"bL":["1"],"y":["1"],"l":["1"]},"T":{"dS":["1"],"bM":["1"],"bL":["1"],"y":["1"],"l":["1"]},"el":{"bQ":[],"W":[]},"fz":{"W":[]},"fU":{"W":[]},"f5":{"b9":[]},"c4":{"cC":[]},"fm":{"cC":[]},"fn":{"cC":[]},"fS":{"cC":[]},"fP":{"cC":[]},"d8":{"cC":[]},"fN":{"W":[]},"hk":{"W":[]},"b4":{"H":["1","2"],"lu":["1","2"],"X":["1","2"],"H.K":"1","H.V":"2"},"ag":{"y":["1"],"l":["1"],"l.E":"1"},"e7":{"U":["1"]},"cF":{"y":["1"],"l":["1"],"l.E":"1"},"ab":{"U":["1"]},"aR":{"y":["ai<1,2>"],"l":["ai<1,2>"],"l.E":"ai<1,2>"},"e6":{"U":["ai<1,2>"]},"Z":{"b4":["1","2"],"H":["1","2"],"lu":["1","2"],"X":["1","2"],"H.K":"1","H.V":"2"},"ck":{"N":[]},"dt":{"N":[]},"be":{"N":[]},"ad":{"N":[]},"fy":{"pE":[],"i2":[]},"eN":{"fJ":[]},"fW":{"l":["fJ"],"l.E":"fJ"},"dn":{"U":["fJ"]},"dh":{"c8":[],"a5":[],"S":[]},"bK":{"aS":[],"bS":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"c8":{"a5":[],"S":[]},"eg":{"a5":[],"a6":[]},"e9":{"li":[],"a5":[],"a6":[],"S":[]},"av":{"aQ":["1"],"a5":[],"a6":[]},"c9":{"D":["h"],"av":["h"],"w":["h"],"aQ":["h"],"y":["h"],"a5":[],"a6":[],"l":["h"],"a1":["h"]},"aS":{"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"]},"dj":{"c9":[],"b3":[],"D":["h"],"av":["h"],"w":["h"],"aQ":["h"],"y":["h"],"a5":[],"a6":[],"l":["h"],"a1":["h"],"S":[],"D.E":"h","a1.E":"h"},"ec":{"c9":[],"db":[],"D":["h"],"av":["h"],"w":["h"],"aQ":["h"],"y":["h"],"a5":[],"a6":[],"l":["h"],"a1":["h"],"S":[],"D.E":"h","a1.E":"h"},"fF":{"aS":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"ed":{"aS":[],"e1":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"ef":{"aS":[],"ln":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"eh":{"aS":[],"lK":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"ei":{"aS":[],"cg":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"ek":{"aS":[],"D":["c"],"av":["c"],"w":["c"],"aQ":["c"],"y":["c"],"a5":[],"a6":[],"l":["c"],"a1":["c"],"S":[],"D.E":"c","a1.E":"c"},"h4":{"W":[]},"dC":{"bQ":[],"W":[]},"f9":{"U":["1"]},"dB":{"l":["1"],"l.E":"1"},"aX":{"W":[]},"eG":{"h0":["1"]},"Y":{"aD":["1"]},"f6":{"n3":["1"],"nr":["1"],"cR":["1"]},"dp":{"fZ":["1"],"f6":["1"],"n3":["1"],"nr":["1"],"cR":["1"]},"dq":{"f8":["1"],"ew":["1"]},"dr":{"eH":["1"],"fQ":["1"],"cR":["1"]},"eH":{"fQ":["1"],"cR":["1"]},"f8":{"ew":["1"]},"cO":{"ci":["1"]},"h1":{"ci":["@"]},"bb":{"bM":["1"],"lv":["1"],"bL":["1"],"y":["1"],"l":["1"]},"aU":{"bb":["1"],"bM":["1"],"lv":["1"],"bL":["1"],"y":["1"],"l":["1"]},"bW":{"U":["1"]},"H":{"X":["1","2"]},"bM":{"bL":["1"],"y":["1"],"l":["1"]},"f3":{"bM":["1"],"bL":["1"],"y":["1"],"l":["1"]},"h8":{"H":["u","@"],"X":["u","@"],"H.K":"u","H.V":"@"},"h9":{"an":["u"],"y":["u"],"l":["u"],"an.E":"u","l.E":"u"},"fA":{"fo":["f?","u"]},"h":{"aA":[],"bD":["aA"]},"c":{"aA":[],"bD":["aA"]},"w":{"y":["1"],"l":["1"]},"aA":{"bD":["aA"]},"u":{"bD":["u"],"i2":[]},"h3":{"da":[]},"dP":{"W":[]},"bQ":{"W":[]},"b2":{"W":[]},"eq":{"W":[]},"fu":{"W":[]},"eA":{"W":[]},"fT":{"W":[]},"bO":{"W":[]},"fp":{"W":[]},"fG":{"W":[]},"ev":{"W":[]},"hi":{"b9":[]},"li":{"a6":[]},"ln":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"bS":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"q5":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"pc":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"lK":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"e1":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"cg":{"w":["c"],"y":["c"],"a6":[],"l":["c"]},"b3":{"w":["h"],"y":["h"],"a6":[],"l":["h"]},"db":{"w":["h"],"y":["h"],"a6":[],"l":["h"]},"cW":{"da":[]},"L":{"I":[]},"M":{"I":[],"cP":[]},"ao":{"ba":[],"I":[]},"al":{"cP":[]},"ds":{"da":[]},"bf":{"I":[]},"bY":{"ba":[],"I":[]},"aZ":{"I":[]},"ba":{"I":[]},"aK":{"ba":[],"I":[]},"bd":{"ba":[],"I":[]},"dY":{"da":[]},"ar":{"da":[]},"c7":{"da":[]},"bH":{"da":[]}}'))
A.qA(v.typeUniverse,JSON.parse('{"ff":2,"av":1,"ci":1,"f3":1,"fr":2}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",i:"The number of bytes to view must be a multiple of 4",f:"Unescaped control character in string at "}
var t=(function rtii(){var s=A.aM
return{bm:s("@<~>"),v:s("aX"),bP:s("bD<@>"),M:s("T<u>"),W:s("y<@>"),fz:s("W"),mC:s("c5"),fn:s("e_"),Y:s("cC"),gN:s("l<bJ>"),id:s("l<h>"),fm:s("l<c>"),mr:s("t<b3>"),fa:s("t<db>"),aQ:s("t<e1>"),jc:s("t<cE>"),iu:s("t<w<cP>>"),lj:s("t<w<I>>"),e:s("t<bJ>"),aA:s("t<bK>"),G:s("t<f>"),b3:s("t<b5>"),p9:s("t<ep>"),eh:s("t<+(w<I>,w<cP>)>"),kk:s("t<+(f,ar)>"),hr:s("t<+(+(f,ar),+originalRgb,path,property,slot(c?,w<u>,ar,u?))>"),fK:s("t<aT>"),s:s("t<u>"),d:s("t<F>"),bs:s("t<bS>"),dz:s("t<bU>"),Q:s("t<cP>"),dq:s("t<cQ>"),k:s("t<ap>"),hi:s("t<ax>"),gs:s("t<hb>"),o:s("t<I>"),lQ:s("t<L>"),ml:s("t<al>"),gt:s("t<ay>"),t:s("t<h>"),B:s("t<@>"),X:s("t<c>"),mQ:s("t<db?>"),iP:s("t<w<h>?>"),dI:s("t<bq?>"),dM:s("t<f?>"),k2:s("t<b6?>"),ff:s("t<aT?>"),gP:s("t<F?>"),n1:s("t<ap?>"),jf:s("t<ay?>"),fe:s("t<c_?>"),g2:s("t<aA>"),T:s("dc"),m:s("a5"),dY:s("bF"),dX:s("aQ<@>"),g:s("Z<f,f>"),ng:s("Z<f,cN>"),f8:s("Z<ap,c>"),bR:s("Z<al,cY>"),eB:s("Z<X<u,@>,ao>"),hf:s("Z<f,at<b6>>"),dl:s("Z<f,at<h>>"),kP:s("Z<bU,+(c,c,c)>"),eG:s("Z<cj,at<bq>>"),ez:s("w<f>"),c_:s("w<b5>"),nC:s("w<+(f,ar)>"),bF:s("w<u>"),x:s("w<F>"),p3:s("w<u3>"),R:s("w<cP>"),pi:s("w<cQ>"),fd:s("w<nm>"),u:s("w<I>"),lI:s("w<L>"),fW:s("w<ay>"),bd:s("w<h>"),j:s("w<@>"),L:s("w<c>"),ad:s("c7"),bB:s("ar"),i3:s("dg"),nK:s("bH"),g6:s("bJ"),P:s("X<u,@>"),ac:s("X<ap,c>"),f:s("X<@,@>"),E:s("X<c,ap>"),hs:s("X<u,+lastTouch,requiredFrames(c,c)>"),ly:s("X<ap,+(c,e)>"),a:s("dh"),dQ:s("c9"),aj:s("aS"),Z:s("bK"),b:s("aw"),K:s("f"),a8:s("cb"),lZ:s("tE"),aK:s("+()"),kE:s("+contentKey,entryKey,frame,frameIndex,height,poster,requestId,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),mO:s("+contentKey,entryKey,frameIndex,frameStep,height,poster,requestId,startFrame,surfaceHandle,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),om:s("+contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),iK:s("+entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,transferBytes,vectorRendered,workerRamBytes(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),cY:s("+cancelSlot,cancelToken,contentKey,entryKey,frameStep,height,poster,requestId,startFrame,stripCount,stripStart,totalFrames,width(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),nt:s("+(f?)"),es:s("+compressedCount,cropH,cropW,cropX,cropY,entryDiskBytes,entryKey,fpHi,fpLo,geometryCopyBytes,kernelCalls,pixels,renderMicros,requestId,slotMap,stripCount,stripHeight,stripStart,stripWidth,transferBytes,uniqueCount,vectorCount,workerRamBytes(f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?,f?)"),ia:s("+(bI,ar)"),km:s("+(X<u,@>,e)"),j7:s("+(f,ar)"),ni:s("+(p,p)"),bj:s("+(c,e)"),oQ:s("+lastTouch,requiredFrames(c,c)"),nH:s("+entryKey(f?,f?)"),os:s("+sharedCacheId(f?,f?)"),c6:s("+contentKey,requestId(f?,f?,f?)"),gx:s("+contentKey,scene(f?,f?,f?)"),b1:s("+entryKey,workerRamBytes(f?,f?,f?)"),e2:s("+message,requestId(f?,f?,f?)"),dN:s("+bytes,contentKey,options(f?,f?,f?,f?)"),ai:s("+(u,h,h,h,h)"),fA:s("+deduplicateUploads,diskDirectory,maximumDiskBytes,maximumRamBytes(f?,f?,f?,f?,f?)"),dc:s("+bytes,contentKey,options,sourceId,theme(f?,f?,f?,f?,f?,f?)"),I:s("fJ"),in:s("bL<f>"),gi:s("bL<u>"),l:s("b9"),N:s("u"),A:s("F"),aJ:s("S"),do:s("bQ"),jv:s("a6"),D:s("bS"),cx:s("dm"),o_:s("eD<cX>"),cI:s("dp<f?>"),c:s("bU"),iQ:s("cN"),oh:s("eK"),p:s("cP"),_:s("Y<@>"),hy:s("Y<c>"),cU:s("Y<~>"),eq:s("ba"),iB:s("cj"),ct:s("M"),C:s("ap"),bY:s("aU<X<u,@>>"),gF:s("aU<f>"),eP:s("aU<I>"),lH:s("aU<c_>"),J:s("ax"),bQ:s("u9"),n:s("I"),cf:s("bd"),aP:s("hd"),nS:s("cX"),oU:s("at<bq>"),lP:s("at<b6>"),hN:s("at<h>"),kx:s("L"),gL:s("f7<f?>"),dd:s("hg"),be:s("cY"),r:s("al"),cl:s("ay"),a9:s("c_"),y:s("p"),iW:s("p(f)"),i:s("h"),z:s("@"),mY:s("@()"),w:s("@(f)"),U:s("@(f,b9)"),S:s("c"),hB:s("b3(@,e,b3?,c,c)?"),gK:s("aD<aw>?"),mU:s("a5?"),mi:s("w<@>?"),kl:s("w<c>?"),lG:s("X<u,u>?"),f9:s("X<u,F>?"),h:s("X<u,@>?"),lx:s("X<+(u,h,h,h,h),bU>?"),jg:s("X<u,+(X<u,@>,e)>?"),eo:s("bK?"),iD:s("f?"),bT:s("ep?"),ja:s("bL<f>?"),et:s("bL<c_>?"),bl:s("u?"),mc:s("F?"),nh:s("bS?"),dU:s("eK?"),lT:s("ci<@>?"),F:s("bV<@,@>?"),ku:s("cj?"),ji:s("M?"),V:s("ha?"),ib:s("ax?"),l7:s("cX?"),oi:s("f4?"),iw:s("ay?"),gH:s("c_?"),fU:s("p?"),a5:s("p()?"),jX:s("h?"),aV:s("c?"),jh:s("aA?"),jE:s("~()?"),q:s("aA"),H:s("~"),O:s("~()"),i6:s("~(f)"),b9:s("~(f,b9)"),lc:s("~(u,@)"),oI:s("~(I)"),gJ:s("~(h,h)"),n0:s("~(h,h,h,h,h,h,h,h)"),lD:s("~(c,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.at=J.fv.prototype
B.a=J.t.prototype
B.I=J.e3.prototype
B.b=J.e4.prototype
B.au=J.dc.prototype
B.d=J.dd.prototype
B.v=J.cD.prototype
B.av=J.bF.prototype
B.aw=J.e5.prototype
B.a6=A.e9.prototype
B.e=A.dj.prototype
B.h=A.ec.prototype
B.f=A.ed.prototype
B.aN=A.ef.prototype
B.S=A.eh.prototype
B.k=A.ei.prototype
B.o=A.bK.prototype
B.a7=J.fH.prototype
B.U=J.dm.prototype
B.af=new A.dW(A.aM("dW<0&>"))
B.c0=new A.fs()
B.W=new A.fs()
B.X=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.ag=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.al=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.ah=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.ak=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.aj=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.ai=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.Y=function(hooks) { return hooks; }

B.B=new A.fA()
B.am=new A.fG()
B.i=new A.ij()
B.an=new A.iz()
B.n=new A.iA()
B.Z=new A.h1()
B.c=new A.hh()
B.G=new A.hi()
B.a_=new A.dY(0,"strict")
B.q=new A.dY(1,"lenient")
B.a2=s([],t.e)
B.H=new A.dZ(null,B.a2)
B.ao=new A.bo("Incompatible FastLottie worker host",null,null)
B.ap=new A.bo("Compressed scene payload must be decoded before worker registration",null,null)
B.aq=new A.bo("Invalid raster worker request",null,null)
B.ar=new A.bo("Expected JSON object at root",null,null)
B.as=new A.bo("Lottie gzip payload exceeds decode budget",null,null)
B.ax=new A.hM(null)
B.j=s([0],t.t)
B.r=s([0,0],t.t)
B.w=s([0,0,0],t.t)
B.ay=s([1],t.t)
B.x=s([100],t.t)
B.az=s([100,100],t.t)
B.aA=s([5],t.t)
B.A=new A.bH(0,"slot")
B.P=new A.bH(1,"path")
B.Q=new A.bH(2,"originalColor")
B.R=new A.bH(3,"all")
B.aB=s([B.A,B.P,B.Q,B.R],A.aM("t<bH>"))
B.aC=s([10,7,2,7,0,0,0],t.X)
B.aD=s(["assets","comps"],t.s)
B.p=new A.ar(0,"color")
B.t=new A.ar(1,"opacity")
B.F=new A.ar(2,"strokeWidth")
B.O=new A.ar(3,"rotation")
B.C=new A.ar(4,"position")
B.y=new A.ar(5,"scale")
B.z=new A.ar(6,"gradient")
B.aE=s([B.p,B.t,B.F,B.O,B.C,B.y,B.z],A.aM("t<ar>"))
B.K=s([],A.aM("t<e_>"))
B.a3=s([],t.s)
B.J=s([],t.Q)
B.M=s([],t.o)
B.a1=s([],A.aM("t<p>"))
B.a0=s([],t.t)
B.L=s([],t.B)
B.aF=s([],A.aM("t<+(p,p)>"))
B.aG=s(["fonts","chars","props"],t.s)
B.a4=s([1,10,100,1000,1e4,1e5,1e6,1e7,1e8,1e9,1e10,1e11,1e12,1e13,1e14,1e15,1e16],t.t)
B.N=new A.c7(0,"replace")
B.a5=new A.c7(1,"add")
B.aK=new A.c7(2,"multiply")
B.aH=s([B.N,B.a5,B.aK],A.aM("t<c7>"))
B.aI=s(["_initialize","malloc","free","fastlottie_clear_pixels","fastlottie_fill_solid_spans_v2","fastlottie_blend_rect","fastlottie_blend_solid_v2","fastlottie_inner_shadow","fastlottie_gradient_spans_v2","fastlottie_composite_matte","fl_dense_new","fl_dense_free","fl_dense_trim","fl_dense_raster","fl_dense_raster_solid","fl_bezier_fill_solid"],t.s)
B.aJ=s([10,7,7,7,7,7],t.X)
B.E=s([1,10,100,1000,1e4,1e5,1e6,1e7,1e8,1e9,1e10,1e11,1e12,1e13,1e14,1e15],t.t)
B.aL=new A.bI(B.R,B.a3,null)
B.T={}
B.u=new A.cB(B.T,[],A.aM("cB<u,F>"))
B.aM=new A.cB(B.T,[],A.aM("cB<@,@>"))
B.bd=new A.eS(4)
B.a8=new A.C(0,0)
B.be=new A.C(0,-1)
B.bf=new A.C(1,4)
B.bg=new A.C(2,0)
B.bh=new A.C(3,1)
B.bi=new A.C(4,1)
B.bj=new A.C(5,1)
B.bk=new A.C(!1,!1)
B.bl=new A.C(null,null)
B.bm=new A.aL(0,0,0)
B.bn=new A.cn([0/0,0/0,0/0,0/0])
B.bo=new A.bs(0,0,0,0)
B.b2={ty:0,nm:1,mn:2,ix:3,a:4,p:5,s:6,r:7,so:8,eo:9}
B.bp=new A.T(B.b2,10,t.M)
B.b1={ty:0,nm:1,mn:2,ix:3,hd:4,c:5,o:6,r:7,w:8,lc:9,lj:10,ml:11,ml2:12,d:13,bm:14,g:15,s:16,e:17,t:18,h:19,a:20}
B.bq=new A.T(B.b1,21,t.M)
B.aP={v:0,i:1,o:2,c:3}
B.br=new A.T(B.aP,4,t.M)
B.b3={ty:0,nm:1,mn:2,c:3,o:4,a:5,s:6,d:7,ch:8,bm:9,no:10}
B.bs=new A.T(B.b3,11,t.M)
B.aU={ty:0,nm:1,mn:2,ix:3,v:4}
B.a9=new A.T(B.aU,5,t.M)
B.b8={t:0,s:1,e:2,h:3,i:4,o:5,to:6,ti:7,n:8}
B.bt=new A.T(B.b8,9,t.M)
B.aY={inv:0,mode:1,pt:2,o:3,x:4,nm:5}
B.bu=new A.T(B.aY,6,t.M)
B.b6={ddd:0,ind:1,ty:2,nm:3,sr:4,st:5,ip:6,op:7,ks:8,shapes:9,parent:10,ao:11,bm:12,tt:13,td:14,tp:15,masksProperties:16,hasMask:17,ef:18,hd:19,cl:20,ln:21,refId:22,w:23,h:24,ct:25,sw:26,sh:27,sc:28,tm:29,sy:30}
B.bv=new A.T(B.b6,31,t.M)
B.b0={a:0,k:1,ix:2,x:3,l:4}
B.aa=new A.T(B.b0,5,t.M)
B.bc={v:0,fr:1,ip:2,op:3,w:4,h:5,nm:6,ddd:7,assets:8,layers:9,markers:10,meta:11,fonts:12,chars:13,slots:14,tgs:15,comps:16,fitz:17,props:18}
B.bw=new A.T(B.bc,19,t.M)
B.b9={ty:0,nm:1,mn:2,ix:3,hd:4,it:5,np:6,cix:7,bm:8,cl:9}
B.bx=new A.T(B.b9,10,t.M)
B.b4={hix:0}
B.ab=new A.T(B.b4,1,t.M)
B.aT={s:0,x:1,y:2,ix:3}
B.by=new A.T(B.aT,4,t.M)
B.bb={sid:0,a:1,k:2,ix:3,x:4,l:5}
B.bz=new A.T(B.bb,6,t.M)
B.b5={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,c:6,o:7,m:8,tr:9}
B.bA=new A.T(B.b5,10,t.M)
B.aR={ty:0,nm:1,mn:2,ix:3,hd:4,ks:5,ind:6,d:7,bm:8}
B.bB=new A.T(B.aR,9,t.M)
B.aV={ty:0,nm:1,mn:2,ix:3,hd:4,mm:5,bm:6,cix:7}
B.bC=new A.T(B.aV,8,t.M)
B.ac=new A.T(B.T,0,t.M)
B.aS={a:0,s:1,i:2,f:3,n:4}
B.bD=new A.T(B.aS,5,t.M)
B.ba={ty:0,nm:1,mn:2,ix:3,hd:4,sy:5,pt:6,p:7,r:8,ir:9,is:10,or:11,os:12,d:13,bm:14}
B.bE=new A.T(B.ba,15,t.M)
B.aO={ty:0,nm:1,np:2,mn:3,ix:4,en:5,ef:6}
B.bF=new A.T(B.aO,7,t.M)
B.aQ={ty:0,nm:1,mn:2,ix:3,hd:4,p:5,s:6,r:7,d:8,bm:9}
B.bG=new A.T(B.aQ,10,t.M)
B.b_={n:0,nm:1,v:2}
B.bH=new A.T(B.b_,3,t.M)
B.aZ={ty:0,nm:1,mn:2,ix:3,hd:4,s:5,e:6,o:7,m:8,bm:9}
B.bI=new A.T(B.aZ,10,t.M)
B.aX={ty:0,nm:1,mn:2,ix:3,hd:4,a:5,p:6,s:7,r:8,o:9,sk:10,sa:11,rx:12,ry:13,rz:14,or:15}
B.bJ=new A.T(B.aX,16,t.M)
B.aW={ty:0,nm:1,mn:2,ix:3,hd:4,bm:5,r:6}
B.bK=new A.T(B.aW,7,t.M)
B.b7={p:0,k:1}
B.bL=new A.T(B.b7,2,t.M)
B.bM=A.bl("ts")
B.bN=A.bl("li")
B.bO=A.bl("b3")
B.bP=A.bl("db")
B.bQ=A.bl("pc")
B.bR=A.bl("e1")
B.bS=A.bl("ln")
B.bT=A.bl("f")
B.bU=A.bl("lK")
B.bV=A.bl("cg")
B.bW=A.bl("q5")
B.bX=A.bl("bS")
B.l=new A.e(null,null)
B.bY=new A.e(B.l,"layers")
B.ad=new A.ds(0,"fill")
B.bZ=new A.ds(1,"setMatte")
B.ae=new A.ds(2,"control")
B.m=new A.cW(0,"empty")
B.D=new A.cW(1,"flq")
B.c_=new A.cW(2,"rle32")
B.V=new A.cW(3,"rawU32")})();(function staticFields(){$.jA=null
$.aW=A.i([],t.G)
$.mU=null
$.mV=null
$.i6=0
$.lC=A.rl()
$.mB=null
$.mA=null
$.oe=null
$.o5=null
$.oj=null
$.kB=null
$.kK=null
$.ma=null
$.jN=A.i([],A.aM("t<w<f>?>"))
$.dE=null
$.fg=null
$.fh=null
$.lV=!1
$.a_=B.n
$.mS=1
$.q=null
$.m6=null
$.ae=0
$.dI=0
$.ea=null
$.di=0})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"tu","om",()=>A.kD("_$dart_dartClosure"))
s($,"tt","mf",()=>A.kD("_$dart_dartClosure_dartJSInterop"))
s($,"u5","oD",()=>A.i_(0))
s($,"un","oL",()=>B.n.cs(B.n,A.aM("aD<~>()").a(new A.kP()),A.aM("aD<~>")))
s($,"uk","oK",()=>A.i([new J.fw()],A.aM("t<et>")))
s($,"tU","ot",()=>A.bR(A.ix({
toString:function(){return"$receiver$"}})))
s($,"tV","ou",()=>A.bR(A.ix({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"tW","ov",()=>A.bR(A.ix(null)))
s($,"tX","ow",()=>A.bR(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"u_","oz",()=>A.bR(A.ix(void 0)))
s($,"u0","oA",()=>A.bR(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"tZ","oy",()=>A.bR(A.ng(null)))
s($,"tY","ox",()=>A.bR(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"u2","oC",()=>A.bR(A.ng(void 0)))
s($,"u1","oB",()=>A.bR(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"u4","mn",()=>A.q6())
s($,"tx","mg",()=>$.oL())
s($,"ue","oJ",()=>A.i_(4096))
s($,"uc","oH",()=>new A.k3().$0())
s($,"ud","oI",()=>new A.k2().$0())
s($,"ui","dN",()=>A.ct(B.bT))
s($,"tI","mk",()=>{A.pA()
return $.i6})
s($,"tr","me",()=>A.ej(0))
s($,"tq","hu",()=>A.i_(0))
s($,"tG","oq",()=>A.ej(16384))
s($,"tF","op",()=>A.i_(65536))
s($,"uf","mp",()=>A.fK("content\\('([^']*)'\\)"))
s($,"u8","oG",()=>A.fK("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*transform\\.[xy]Position;\\s*$"))
s($,"u6","oE",()=>A.fK("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*((?:content\\('[^']*'\\)\\.)+)(transform\\.scale|transform\\.rotation|opacity);\\s*$"))
s($,"u7","oF",()=>A.fK('[\\\\"\\x00-\\x1f]'))
s($,"ua","mo",()=>A.fK("^var \\$bm_rt;\\s*\\$bm_rt\\s*=\\s*thisComp\\.layer\\('([^']*)'\\)\\.((?:content\\('[^']*'\\)\\.)+)path;\\s*$"))
s($,"ub","bA",()=>{var r=null,q=$.b1()
return A.hj(q,q,$.cw(),$.V(),$.aP(),r,r,r,r)})
s($,"uj","mq",()=>new A.ft(new WeakMap(),"lottieExprHint",A.aM("ft<p>")))
s($,"tv","hv",()=>A.p7(A.ly(0)))
s($,"tz","mh",()=>A.ly(0))
s($,"ty","lc",()=>A.lx(0))
s($,"tA","mi",()=>A.hY(0))
s($,"tB","mj",()=>new A.f4(A.lx(0),A.lx(0)))
s($,"tC","oo",()=>A.ly(0))
s($,"tR","V",()=>A.ey(A.eb(A.i([0],t.t)),!1))
s($,"tQ","d6",()=>A.ey(A.eb(A.i([1],t.t)),!1))
s($,"tO","aP",()=>A.ey(A.eb(A.i([100],t.t)),!1))
s($,"tS","b1",()=>A.ey(A.eb(A.i([0,0],t.t)),!1))
s($,"tP","cw",()=>A.ey(A.eb(A.i([100,100],t.t)),!1))
s($,"tT","le",()=>A.ey(A.eb(A.i([0,0,0],t.t)),!0))
s($,"tN","ld",()=>A.q1())
s($,"tM","mm",()=>A.q0())
s($,"ul","mr",()=>A.ej(16384))
s($,"ug","cx",()=>A.hY(0))
s($,"uh","hw",()=>A.ej(0))
s($,"tH","or",()=>A.hY(8))
s($,"tw","on",()=>A.hY(0))
s($,"tL","os",()=>A.ej(16384))
s($,"tK","ml",()=>A.ej(2048))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.c8,ArrayBuffer:A.dh,ArrayBufferView:A.eg,DataView:A.e9,Float32Array:A.dj,Float64Array:A.ec,Int16Array:A.fF,Int32Array:A.ed,Int8Array:A.ef,Uint16Array:A.eh,Uint32Array:A.ei,Uint8ClampedArray:A.ek,CanvasPixelArray:A.ek,Uint8Array:A.bK})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.av.$nativeSuperclassTag="ArrayBufferView"
A.eO.$nativeSuperclassTag="ArrayBufferView"
A.eP.$nativeSuperclassTag="ArrayBufferView"
A.c9.$nativeSuperclassTag="ArrayBufferView"
A.eQ.$nativeSuperclassTag="ArrayBufferView"
A.eR.$nativeSuperclassTag="ArrayBufferView"
A.aS.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$2$0=function(){return this()}
Function.prototype.$1$0=function(){return this()}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$6=function(a,b,c,d,e,f){return this(a,b,c,d,e,f)}
Function.prototype.$9=function(a,b,c,d,e,f,g,h,i){return this(a,b,c,d,e,f,g,h,i)}
Function.prototype.$8=function(a,b,c,d,e,f,g,h){return this(a,b,c,d,e,f,g,h)}
Function.prototype.$12=function(a,b,c,d,e,f,g,h,i,j,k,l){return this(a,b,c,d,e,f,g,h,i,j,k,l)}
Function.prototype.$7=function(a,b,c,d,e,f,g){return this(a,b,c,d,e,f,g)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.t9
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()