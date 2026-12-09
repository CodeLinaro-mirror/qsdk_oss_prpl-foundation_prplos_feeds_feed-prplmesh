{# PROVISORY (PPM-4386): skip the CAC on the DFS channel of the backhaul STA (mod-whm-qca-ipq95xx), 5GHz radios of extenders only. #}
{# Remove with the module feature once QCA sets dfs_available_from_sta without ucode. #}
{% if (BD.CpeOpmode == "extender") : %}
%populate {
    object WiFi {
        object Radio {
{% for ( let Radio in BD.Radios ) : if (Radio.OperatingFrequency == "5GHz") : %}
            object '{{Radio.Alias}}' {
                object Vendor {
                    parameter DfsAvailableFromSta = true;
                }
            }
{% endif; endfor; %}
        }
    }
}
{% endif %}
