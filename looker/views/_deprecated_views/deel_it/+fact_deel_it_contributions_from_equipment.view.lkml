# include: "../base/fact_deel_it_contributions_from_equipment.view.lkml"

# view: +fact_deel_it_contributions_from_equipment {
#   ## Owner: 'PETE_OWLETT' ;;
#   ## Created date: 20241024 ;;
#   ## Updated date: 20241024 ;;
#   ## Description: 'Extended fact_deel_it_contributions_from_equipment view' ;;

#   ##################
#   # ------SETS------#
#   ##################

#   #{
#     set: detail {
#       fields: [reporting_date_month, organization_name, customer_acquisition_channel_l1, hofy_subsidiary_name, parent_product_category, product_category, user_country_code, user_region]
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
#   measure: sum_cm1_margin_usd {
#     label: "Total Estimate CM1 Margin (USD)"
#     group_label: "Margin"
#     type: sum
#     sql: ${cm1_margin_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: usd
#   }

#   #}
# }
