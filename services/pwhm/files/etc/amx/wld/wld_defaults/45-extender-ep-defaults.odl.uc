{% if (BD.CpeOpmode == "extender") : %}
%populate {
    object WiFi {
        object EndPoint {
{% for ( let Itf in BD.Interfaces ) : if ( BDfn.isInterfaceWirelessEp(Itf.Name) ) : %}
{% RadioIndex = BDfn.getRadioIndex(Itf.OperatingFrequency); if (RadioIndex >= 0) : %}
            object {{Itf.Alias}} {
{% if (Itf.OperatingFrequency == "5GHz") : %}
                object WPS {
                    parameter Enable = 1;
                }
{% endif %}
                object DPP {
                    parameter Enable = 1;
                    parameter Role = "Enrollee";
                }
            }
{% endif %}
{% endif; endfor; %}
        }
    }
}
{% endif %}
