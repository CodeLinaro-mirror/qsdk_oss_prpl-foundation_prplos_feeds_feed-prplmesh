include $(TOPDIR)/rules.mk

PKG_NAME:=prplmesh
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_VERSION:=3ea9c8b4d28ccf419792522f43301e7fa21905bb
PKG_SOURCE_URL:=https://gitlab.com/prpl-foundation/prplmesh/prplMesh.git
PKG_MIRROR_HASH:=8ea91ec905070169e2136cb584c3a1c4779b280aae1e89648ceadf99b844f5ff
PKG_SOURCE_DATE:=2026-11-02
PKG_MAINTAINER:=Cihangir Odabas <cihangir.odabas@prplfoundation.org>
PKG_LICENSE:=BSD-2-Clause-Patent
PKG_LICENSE_FILES:=LICENSE
PKG_SOURCE_SUBMODULES:=skip

PRPLMESH_VERSION:=$(subst -,.,$(PKG_SOURCE_DATE))
PRPLMESH_REVISION:=$(PKG_SOURCE_VERSION)

ifeq ($(CONFIG_USE_PRPLMESH_WHM),y)
PRPLMESH_FILES_DIR:=files_prplos
else
PRPLMESH_FILES_DIR:=files_openwrt
endif

PKG_BUILD_PARALLEL:=1
PKG_CONFIG_DEPENDS:= \
	CONFIG_WIRELESS_STA \
	CONFIG_TARGET_intel_x86 \
	CONFIG_TARGET_intel_mips \
	CONFIG_TARGET_brcmbca \
	CONFIG_USE_PRPLMESH_WHM \
	CONFIG_PRPLMESH_ENABLE_UNIT_TESTS \
	CONFIG_PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND \
	CONFIG_PRPLMESH_ENABLE_MQTT \
	CONFIG_PRPLMESH_ENABLE_MQTT_DM \
	CONFIG_PRPLMESH_ENABLE_IEEE80211_BN

CMAKE_BINARY_SUBDIR:=build

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/cmake.mk

define Package/prplmesh/default
	SECTION:=net
	CATEGORY:=prpl Foundation
	SUBMENU:=prplMesh
	TITLE:=prplmesh
	URL:=https://gitlab.com/prpl-foundation/prplmesh/prplMesh/-/blob/master/README.md
	MAINTAINER:=prplfoundation
endef

define Package/prplmesh
	$(Package/prplmesh/default)
	DEPENDS:= \
		+libstdcpp \
		+libpthread \
		+librt \
		+libjson-c \
		+libopenssl \
		+libnl \
		+uci \
		+ubus \
		+ubox \
		+ebtables \
        +libpcap
#	MQTT dependency
	DEPENDS+= \
		+PRPLMESH_ENABLE_MQTT:libmosquitto \
		+PRPLMESH_ENABLE_MQTT:mosquitto
#	intel_mips and intel_x86 specific dependencies:
	DEPENDS+= \
		+TARGET_intel_mips:dwpal_6x-uci \
		+TARGET_intel_mips:iwlwav-hostap-uci \
		+TARGET_intel_mips:libsafec3 \
		+TARGET_intel_mips:bridge-ugw \
		+(TARGET_intel_x86&&PACKAGE_mod-whm):dwpal_6x-uci-osp \
		+(TARGET_intel_x86&&PACKAGE_mod-whm):iwlwav-hostap-ng-uci \
		+(TARGET_intel_x86&&PACKAGE_mod-whm-debug):dwpal_6x-uci-osp-debug \
		+(TARGET_intel_x86&&PACKAGE_mod-whm-debug):iwlwav-hostap-ng-uci-debug \
		+TARGET_intel_x86:libsafec3 \
		+TARGET_intel_x86:bridge
#	non-intel_x86 and non-intel_mips:
	DEPENDS+= \
		+!(TARGET_intel_x86||TARGET_intel_mips):kmod-sched-act-vlan \
		+!(TARGET_intel_x86||TARGET_intel_mips):kmod-sched-core \
		+!(TARGET_intel_x86||TARGET_intel_mips):kmod-sched-flower \
		+!(TARGET_intel_x86||TARGET_intel_mips):kmod-sched-prio 
#	non-intel_x86 neither non-intel_mips neither broadcom dependencies:
	DEPENDS+= \
		+!(TARGET_intel_x86||TARGET_intel_mips||TARGET_brcmbca||TARGET_ipq95xx||TARGET_ipq53xx||TARGET_ipq54xx||TARGET_ipq96xx||TARGET_ipq52xx):hostapd-openssl \
		+!(TARGET_intel_x86||TARGET_intel_mips||TARGET_brcmbca||TARGET_ipq95xx||TARGET_ipq53xx||TARGET_ipq54xx||TARGET_ipq96xx||TARGET_ipq52xx):wpa-supplicant-openssl
	DEPENDS+= \
		+(PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND&&USE_PRPLMESH_NLHAL):amx-libs-bundle \
		+(PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND&&USE_PRPLMESH_NLHAL):net-services-bundle \
		+(PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND&&!USE_PRPLMESH_NLHAL):libamxb \
		+(PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND&&!USE_PRPLMESH_NLHAL):libamxrt \
		+(PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND&&!USE_PRPLMESH_NLHAL):mod-amxb-ubus
#	pwhm dependency:
	DEPENDS+= +USE_PRPLMESH_WHM:pwhm
endef

define Package/prplmesh-unit-tests
	$(Package/prplmesh/default)
	TITLE+= - unit tests
	DEPENDS:=+prplmesh +@PRPLMESH_ENABLE_UNIT_TESTS
endef

define Package/prplmesh/config
	source "$(SOURCE)/Config.in"
endef

CMAKE_OPTIONS+= \
	-DTARGET_PLATFORM=openwrt \
	-DCMAKE_INSTALL_PREFIX=/opt/prplmesh \
	-DPLATFORM_BUILD_DIR=$(BUILD_DIR) \
	-DPLATFORM_STAGING_DIR=$(STAGING_DIR) \
	-DPLATFORM_INCLUDE_DIR=$(STAGING_DIR)/usr/include

CMAKE_OPTIONS += --log-level=STATUS

# IEEE80211_BN (Wi-Fi 8 / 802.11bn feature support, e.g. NPCA, Wi-Fi 8 Agent
# Capabilities/Operations TLVs etc.,): only selectable (see Config.in) on Wi-Fi 8
# capable platforms (ipq52xx, ipq96xx). There is no dedicated CMake option()
# for this macro, so it is forwarded as a plain preprocessor define via
# CMAKE_C_FLAGS/CMAKE_CXX_FLAGS below.
IEEE80211_BN_CFLAGS:=
ifeq ($(CONFIG_PRPLMESH_ENABLE_IEEE80211_BN),y)
IEEE80211_BN_CFLAGS:= -DIEEE80211_BN
endif

#debug symbols enabled
CMAKE_OPTIONS+= \
	-DCMAKE_BUILD_TYPE=Debug \
	-DCMAKE_C_FLAGS="-g3 $(IEEE80211_BN_CFLAGS)" \
	-DCMAKE_CXX_FLAGS="-Wno-error=deprecated-declarations -g3 $(IEEE80211_BN_CFLAGS)"

ifeq ($(wildcard $(PKG_BUILD_DIR)/.source_dir),)
	CMAKE_OPTIONS += -DPRPLMESH_REVISION=$(PRPLMESH_REVISION)
	CMAKE_OPTIONS += -DPRPLMESH_VERSION=$(PRPLMESH_VERSION)
endif

CMAKE_OPTIONS+=-DPython3_EXECUTABLE=$(STAGING_DIR_HOST)/bin/python3
$(eval $(call TestHostCommand,python3-yaml, \
	Please install the Python3 YAML module, \
	$(STAGING_DIR_HOST)/bin/python3 -c 'import yaml'))

DATAELEMENTS_ROOT_DM:=$(CONFIG_PRPL_CONTROLLER_ROOT_PATH)

ifeq ($(CONFIG_PRPLMESH_ENABLE_AMBIORIX_UBUS_BACKEND),y)
	CMAKE_OPTIONS += -DENABLE_NBAPI=ON
	CMAKE_OPTIONS += -DDATAELEMENTS_ROOT_DM="$(DATAELEMENTS_ROOT_DM)"
	CMAKE_OPTIONS += -DUBUS_SOCK="-DAMBIORIX_BACKEND_PATH=\\\"/usr/bin/mods/amxb/mod-amxb-ubus.so\\\" -DAMBIORIX_BUS_URI=\\\"ubus:/var/run/ubus/ubus.sock\\\""
ifeq ($(CONFIG_USE_PRPLMESH_WHM),y)
	CMAKE_OPTIONS += -DUSE_PRPLMESH_WHM=ON
	CMAKE_OPTIONS += -DWBAPI_SOCK="-DAMBIORIX_WBAPI_BACKEND_PATH=\\\"/usr/bin/mods/amxb/mod-amxb-ubus.so\\\" -DAMBIORIX_WBAPI_BUS_URI=\\\"ubus:/var/run/ubus/ubus.sock\\\""
	CMAKE_OPTIONS += -DUSE_PRPLMESH_NLHAL=OFF
endif
endif

# if NLHAL is enabled, WHM is not enabled
ifeq ($(CONFIG_USE_PRPLMESH_NLHAL),y)
	CMAKE_OPTIONS += -DUSE_PRPLMESH_NLHAL=ON
	CMAKE_OPTIONS += -DENABLE_NBAPI=ON
	# disabling WHM
	CMAKE_OPTIONS += -DUSE_PRPLMESH_WHM=OFF
endif

ifeq ($(CONFIG_TARGET_intel_mips),y)
	CMAKE_OPTIONS+= -DBWL_TYPE=DWPAL \
		-DTARGET_PLATFORM_TYPE=ugw \
		-DCMAKE_FIND_ROOT_PATH="${STAGING_DIR}/opt/intel;${CMAKE_FIND_ROOT_PATH}"
else ifeq ($(CONFIG_TARGET_intel_x86),y)
	CMAKE_OPTIONS+= -DBWL_TYPE=WHM \
		-DTARGET_PLATFORM_TYPE=ugw \
		-DCMAKE_FIND_ROOT_PATH="${STAGING_DIR}/opt/intel;${CMAKE_FIND_ROOT_PATH}"
else ifeq ($(CONFIG_TARGET_ipq95xx),y)
		CMAKE_OPTIONS+= -DTARGET_PLATFORM_TYPE=freedom
else ifeq ($(CONFIG_TARGET_ipq807x),y)
		CMAKE_OPTIONS+= -DTARGET_PLATFORM_TYPE=haze
else ifeq ($(CONFIG_TARGET_mvebu),y)
		CMAKE_OPTIONS+= -DTARGET_PLATFORM_TYPE=turris-omnia
else
	CMAKE_OPTIONS+= -DBWL_TYPE=NL80211 \
		-DTARGET_PLATFORM_TYPE=turris-omnia
endif

ifeq ($(CONFIG_PRPLMESH_ENABLE_UNIT_TESTS),y)
	CMAKE_OPTIONS += -DBUILD_TESTS=ON
endif

ifeq ($(CONFIG_PACKAGE_prplmesh-dm-mapper),y)
	CMAKE_OPTIONS += -DPRPLMESH_DM_MAPPER=ON
endif

# Upstream added ENABLE_IEEE1905_USP (default ON). The controller then fails to start
# without mod-amxb-usp.so / a USP broker, which this image does not ship.
CMAKE_OPTIONS += -DENABLE_IEEE1905_USP=OFF

ifeq ($(CONFIG_PRPLMESH_ENABLE_MQTT),y)
    CMAKE_OPTIONS += -DENABLE_MQTT=ON
else
    CMAKE_OPTIONS += -DENABLE_MQTT=OFF
endif

ifeq ($(CONFIG_PRPLMESH_ENABLE_MQTT_DM),y)
    CMAKE_OPTIONS += -DENABLE_MQTT_DM=ON
else
    CMAKE_OPTIONS += -DENABLE_MQTT_DM=OFF
endif

define Build/Prepare
	$(call Build/Prepare/Default)
	if [ -d $(CURDIR)/$(PRPLMESH_FILES_DIR)/hostapd_dep/include ]; then \
		$(CP) $(CURDIR)/$(PRPLMESH_FILES_DIR)/hostapd_dep/include $(PKG_BUILD_DIR)/; \
	fi
	# Upstream no longer runs the tlvf generators at cmake configure time (ppm-4323, the
	# AutoGenerated dirs are committed). Our patches change the tlvf yaml files, so regenerate
	# the code after the patches are applied.
	cd $(PKG_BUILD_DIR) && $(STAGING_DIR_HOST)/bin/python3 framework/tlvf/tlvf.py \
		framework/tlvf/src framework/tlvf/yaml framework/tlvf/AutoGenerated \
		-c framework/tlvf/tlvf_conf.yaml
	cd $(PKG_BUILD_DIR) && $(STAGING_DIR_HOST)/bin/python3 framework/tlvf/tlvf.py \
		common/beerocks/tlvf/src common/beerocks/tlvf/yaml common/beerocks/tlvf/AutoGenerated \
		-c common/beerocks/tlvf/tlvf_conf.yaml
	cd $(PKG_BUILD_DIR) && $(STAGING_DIR_HOST)/bin/python3 framework/external/enumAutoPrint/enum_auto_print.py
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/usr/lib
	$(INSTALL_DIR) $(1)/usr/include
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/lib/libbml* $(1)/usr/lib/
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/include/beerocks/bml $(1)/usr/include/
endef

define Package/prplmesh/install
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_DIR) $(1)/opt/prplmesh
	$(INSTALL_DIR) $(1)/usr/lib
	$(INSTALL_DIR) $(1)/etc/acl/admin
	$(INSTALL_DIR) $(1)/etc/amx/prplmesh/defaults.d
	$(INSTALL_DIR) $(1)/etc/amx/tr181-device/extensions
	$(INSTALL_DIR) $(1)/etc/amx/tr181-syslog/defaults.d
	$(INSTALL_BIN) ./$(PRPLMESH_FILES_DIR)/etc/init.d/* $(1)/etc/init.d/
ifeq ($(CONFIG_PACKAGE_prplmesh-process-manager),y)
	echo 'enable() { return 0; }' >>$(1)/etc/init.d/prplmesh
endif
	$(INSTALL_BIN) ./$(PRPLMESH_FILES_DIR)/etc/uci-defaults/* $(1)/etc/uci-defaults/
	if [ -d ./$(PRPLMESH_FILES_DIR)/etc/amx/prplmesh/defaults.d ]; then \
		$(CP) ./$(PRPLMESH_FILES_DIR)/etc/amx/prplmesh/defaults.d/* $(1)/etc/amx/prplmesh/defaults.d/; \
	fi
	if [ -d ./$(PRPLMESH_FILES_DIR)/etc/amx/tr181-syslog/defaults.d ]; then \
		$(CP) ./$(PRPLMESH_FILES_DIR)/etc/amx/tr181-syslog/defaults.d/* $(1)/etc/amx/tr181-syslog/defaults.d/; \
	fi
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/bin $(1)/opt/prplmesh/
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/scripts $(1)/opt/prplmesh/
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/lib/*.so* $(1)/usr/lib/
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/share $(1)/opt/prplmesh/
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/config $(1)/opt/prplmesh/
	$(CP) $(PKG_INSTALL_DIR)/etc/acl/admin/prplmesh.json $(1)/etc/acl/admin/
	if [ "$(CONFIG_PACKAGE_prplmesh-dm-mapper)" != "y" ]; then \
		$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/config/controller/odl/01_device-wifi_prplmesh_mapping.odl $(1)/etc/amx/tr181-device/extensions/; \
	fi
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/config/controller/odl/01_device-ieee1905_prplmesh_mapping.odl $(1)/etc/amx/tr181-device/extensions/
endef

define Package/prplmesh-unit-tests/install
	$(INSTALL_DIR) $(1)/opt/prplmesh/tests
	$(CP) $(PKG_INSTALL_DIR)/opt/prplmesh/tests $(1)/opt/prplmesh/
endef

$(eval $(call BuildPackage,prplmesh))
$(eval $(call BuildPackage,prplmesh-unit-tests))
