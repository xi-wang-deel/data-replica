# include: "../base/fact_deel_it_contributions_from_services.view.lkml"

# view: +fact_deel_it_contributions_from_services {
#   ## Owner: 'PETE_OWLETT' ;;
#   ## Created date: 20241024 ;;
#   ## Updated date: 20241024 ;;
#   ## Description: 'Extended fact_deel_it_contributions_from_services view' ;;

#   ##################
#   # ------SETS------#
#   ##################

#   #{
#     set: detail {
#       fields: [invoice_entry_type, organization_name, reporting_date_month]
#     }
#   #}

#   ##################
#   # ---PARAMETERS---#
#   ##################

#   #{
#     # Add parameters as needed
#   #}

#   ##################
#   # ---DIMENSIONS---#
#   ##################

#   #{
#     # Add dimensions as needed
#   #}

#   ##################
#   # ----MEASURES----#
#   ##################

#   #{
#   measure: sum_tcv_usd {
#     label: "Total Contract Value (USD)"
#     group_label: "Margin"
#     type: sum
#     sql: ${tcv_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: usd
#   }
#   measure: sum_cogs_usd {
#     label: "Total Estimated COGS (USD)"
#     group_label: "Margin"
#     type: sum
#     sql: ${cogs_cm1_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: usd
#   }
#   #}
# }
