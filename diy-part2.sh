#!/bin/bash
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# 修改默认IP
sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate

# 删除默认密码
#sed -i "/CYXluq4wUazHjmCDBCqXF/d" package/lean/default-settings/files/zzz-default-settings

# 修改默认主题
# sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' ./feeds/luci/collections/luci/Makefile

# 取消bootstrap为默认主题
#sed -i '/set luci.main.mediaurlbase=\/luci-static\/bootstrap/d' feeds/luci/themes/luci-theme-bootstrap/root/etc/uci-defaults/30_luci-theme-bootstrap

# 修改主机名称
#sed -i 's/OpenWrt/HIWIFI-HC5962/g' package/base-files/files/bin/config_generate

# 修改版本号
sed -i "s/OpenWrt /MOLUN build $(TZ=UTC-8 date "+%Y.%m.%d") @ OpenWrt /g" package/lean/default-settings/files/zzz-default-settings

# 修改默认wifi名称ssid为tymishop
#sed -i 's/ssid=OpenWrt/ssid=tymishop/g' package/kernel/mac80211/files/lib/wifi/mac80211.sh

#开启MU-MIMO
#sed -i 's/mu_beamformer=0/mu_beamformer=1/g' package/kernel/mac80211/files/lib/wifi/mac80211.sh

#wifi加密方式，没有是none
#sed -i 's/encryption=none/encryption=psk2/g' package/kernel/mac80211/files/lib/wifi/mac80211.sh

#wifi密码
#sed -i 's/key=15581822425/key=gds.2021/g' package/kernel/mac80211/files/lib/wifi/mac80211.sh

# 删除软件包
rm -rf package/lean/luci-theme-argon

# Add kernel build user
[ -z $(grep "CONFIG_KERNEL_BUILD_USER=" .config) ] &&
    echo 'CONFIG_KERNEL_BUILD_USER="MOLUN"' >>.config ||
    sed -i 's@\(CONFIG_KERNEL_BUILD_USER=\).*@\1$"MOLUN"@' .config

# Add kernel build domain
[ -z $(grep "CONFIG_KERNEL_BUILD_DOMAIN=" .config) ] &&
    echo 'CONFIG_KERNEL_BUILD_DOMAIN="GitHub Actions"' >>.config ||
    sed -i 's@\(CONFIG_KERNEL_BUILD_DOMAIN=\).*@\1$"GitHub Actions"@' .config
# Fix gn gen.py: force system clang++ instead of CIPD hermetic clang
if [ -f feeds/helloworld/gn/Makefile ]; then
    sed -i 's|\$(PYTHON) \$(HOST_BUILD_DIR)/build/gen.py|CXX=clang++ \$(PYTHON) \$(HOST_BUILD_DIR)/build/gen.py|' feeds/helloworld/gn/Makefile
    grep -n 'CXX=clang++' feeds/helloworld/gn/Makefile
fi

# Fix gn for old GCC 12 libstdc++: avoid std::views on const containers
# (clang 14 + libstdc++ 12 cannot compile ref_view on const unordered_map)
mkdir -p feeds/helloworld/gn/patches
echo 'LS0tIGEvc3JjL2duL3Njb3BlLmgJMjAyNi0xMi0yNCAxNzoyODoyMi4yNTE5MzcyMDAgKzA4MDAKKysrIGIvc3JjL2duL3Njb3BlLmgJMjAyNi0xMi0yNCAxNzoyODoyMy4yNTUxOTg4MDAgKzA4MDAKQEAgLTI0MSwxMiArMjQxLDE2IEBACiAgIC8vIHNjb3Blcy4KICAgdm9pZCBHZXRDdXJyZW50U2NvcGVWYWx1ZXMoS2V5VmFsdWVNYXAqIG91dHB1dCkgY29uc3Q7CiAKLSAgLy8gUmV0dXJucyBhbGwgdmFsdWVzIHNldCBpbiB0aGUgY3VycmVudCBzY29wZSBhcyBhIGxhenkgdmlldyBvZgorICAvLyBSZXR1cm5zIGFsbCB2YWx1ZXMgc2V0IGluIHRoZSBjdXJyZW50IHNjb3BlIGFzIGEgdmVjdG9yIG9mCiAgIC8vIHN0ZDo6cGFpcjxzdGQ6OnN0cmluZ192aWV3LCBjb25zdCBWYWx1ZSo+LgotICBhdXRvIEdldEN1cnJlbnRTY29wZVZhbHVlcygpIGNvbnN0IHsKLSAgICByZXR1cm4gdmFsdWVzXyB8IHN0ZDo6dmlld3M6OnRyYW5zZm9ybShbXShjb25zdCBhdXRvJiBwYWlyKSB7Ci0gICAgICAgICAgICAgcmV0dXJuIHN0ZDo6bWFrZV9wYWlyKHBhaXIuZmlyc3QsICZwYWlyLnNlY29uZC52YWx1ZSk7Ci0gICAgICAgICAgIH0pOworICBzdGQ6OnZlY3RvcjxzdGQ6OnBhaXI8c3RkOjpzdHJpbmdfdmlldywgY29uc3QgVmFsdWUqPj4KKyAgR2V0Q3VycmVudFNjb3BlVmFsdWVzKCkgY29uc3QgeworICAgIHN0ZDo6dmVjdG9yPHN0ZDo6cGFpcjxzdGQ6OnN0cmluZ192aWV3LCBjb25zdCBWYWx1ZSo+PiByZXN1bHQ7CisgICAgcmVzdWx0LnJlc2VydmUodmFsdWVzXy5zaXplKCkpOworICAgIGZvciAoY29uc3QgYXV0byYgcGFpciA6IHZhbHVlc18pIHsKKyAgICAgIHJlc3VsdC5lbXBsYWNlX2JhY2socGFpci5maXJzdCwgJnBhaXIuc2Vjb25kLnZhbHVlKTsKKyAgICB9CisgICAgcmV0dXJuIHJlc3VsdDsKICAgfQogCiAgIC8vIFJldHVybnMgdHJ1ZSBpZiB0aGUgdmFsdWVzIGluIHRoZSBjdXJyZW50IHNjb3BlIGFyZSB0aGUgc2FtZSBhcyBhbGwKLS0tIGEvc3JjL2duL2ZmaS9zY29wZS5jYwkyMDI2LTEyLTI0IDE3OjI4OjIyLjUwMTU2MzUwMCArMDgwMAorKysgYi9zcmMvZ24vZmZpL3Njb3BlLmNjCTIwMjYtMTItMjQgMTc6Mjg6MjMuMjU3MTk4NDAwICswODAwCkBAIC03MSwxMSArNzEsMTEgQEAKIC8vICogbXlfbWFjcm8gd291bGQgY29tcGxhaW4gdGhhdCBpdCBnb3QgYW4gdW5leHBlY3RlZCBwYXJhbWV0ZXIgImZvbyIKIC8vICogbXlfc3RydWN0LnNyY3Mgd291bGQgYWxzbyBiZSBhY2Nlc3NpYmxlLgogU2xpY2VBbnkgR2V0U2NvcGVJdGVtcyhjb25zdCBTY29wZSYgc2NvcGUpIHsKLSAgYXV0byByYW5nZSA9Ci0gICAgICBzY29wZS5HZXRDdXJyZW50U2NvcGVWYWx1ZXMoKSB8IHN0ZDo6dmlld3M6OnRyYW5zZm9ybShbXShhdXRvIHBhaXIpIHsKLSAgICAgICAgcmV0dXJuIEtleVZhbHVle3J1c3Q6OlN0cihwYWlyLmZpcnN0KSwgKnBhaXIuc2Vjb25kfTsKLSAgICAgIH0pOwotICByZXR1cm4gSW50b1NsaWNlKHRvX3ZlYyhyYW5nZSkpOworICBzdGQ6OnZlY3RvcjxLZXlWYWx1ZT4gaXRlbXM7CisgIGZvciAoY29uc3QgYXV0byYgcGFpciA6IHNjb3BlLkdldEN1cnJlbnRTY29wZVZhbHVlcygpKSB7CisgICAgaXRlbXMucHVzaF9iYWNrKEtleVZhbHVle3J1c3Q6OlN0cihwYWlyLmZpcnN0KSwgKnBhaXIuc2Vjb25kfSk7CisgIH0KKyAgcmV0dXJuIEludG9TbGljZShzdGQ6Om1vdmUoaXRlbXMpKTsKIH0KIAogY29uc3QgVmFsdWUqIEdldFZhbHVlKGNvbnN0IFNjb3BlJiBzY29wZSwgcnVzdDo6U3RyIGlkZW50KSB7Cg==' | base64 -d > feeds/helloworld/gn/patches/050-fix-old-libstdcxx-ranges.patch
wc -l feeds/helloworld/gn/patches/050-fix-old-libstdcxx-ranges.patch

# frp 0.70.1 builds its web UI with npm workspaces (needs npm >= 7).
# On the mipsel target CONFIG_NODEJS_18 is not selectable, so the node/host used
# by OpenWrt stays at 12 (npm 6). Build frp with the standalone Node.js 18 that
# the workflow installs at /opt/node18 instead.
if [ -d /opt/node18/bin ] && [ -f feeds/packages/net/frp/Makefile ]; then
    sed -i 's|^PKG_BUILD_DEPENDS:=golang/host node/host$|PKG_BUILD_DEPENDS:=golang/host|' feeds/packages/net/frp/Makefile
    sed -i 's|^\([[:space:]]*\)npm |\1PATH=/opt/node18/bin:$$PATH npm |' feeds/packages/net/frp/Makefile
    grep -n 'PKG_BUILD_DEPENDS\|node18' feeds/packages/net/frp/Makefile
fi
