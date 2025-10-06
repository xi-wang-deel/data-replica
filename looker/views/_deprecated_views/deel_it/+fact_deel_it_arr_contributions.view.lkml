# include: "../base/fact_deel_it_arr_contributions.view.lkml"
#
# view: +fact_deel_it_arr_contributions {
#   ## Owner: 'PETE_OWLETT' ;;
#   ## Created date: 20241024 ;;
#   ## Updated date: 20241024 ;;
#   ## Description: 'Extended fact_deel_it_arr_contributions view' ;;
#
#   ##################
#   # ------SETS------#
#   ##################
#
#   #{
#     set: detail {
#       fields: [arr_type, company_size_segment, revenue_stream_name, cohort_start_date_month]
#     }
#   #}
#
#   ##################
#   # ---PARAMETERS---#
#   ##################
#
#   #{
#     # Add parameters as needed
#   #}
#
#   ##################
#   # ---DIMENSIONS---#
#   ##################
#
#   #{
#     # Add dimensions as needed
#   #}
#
#   ##################
#   # ----MEASURES----#
#   ##################
#
#   #{
#     measure: sum_arr_usd {
#       label: "Total Annualised Run Rate (USD)"
#       group_label: "ARR"
#       type: sum
#       sql: ${arr_usd} ;;
#       drill_fields: [detail*]
#       value_format_name: usd
#     }
#   #}
# }
