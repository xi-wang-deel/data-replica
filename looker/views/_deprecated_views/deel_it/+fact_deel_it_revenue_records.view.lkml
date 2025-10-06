# include: "../_deprecated_views/deel_it/fact_deel_it_revenue_records.view.lkml"

# view: +fact_deel_it_revenue_records {
#   ## Owner: 'PETE_OWLETT' ;;
#   ## Created date: 20241024 ;;
#   ## Updated date: 20241024 ;;
#   ## Description: 'Extended fact_deel_it_revenue_records view' ;;

#   ##################
#   # ------SETS------#
#   ##################

#   #{
#     set: detail {
#       fields: [reporting_date_month, company_size_segment, deel_customer_type, end_user_country_code, hofy_subsidiary_name, invoice_entry_type, new_revenue_type, organization_name, revenue_stream_name, cohort_start_date_month]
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
#   measure: sum_revenue_usd {
#     label: "Total Revenue (USD)"
#     group_label: "Revenue"
#     type: sum
#     sql: ${revenue_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: usd
#   }
#   measure: sum_revenue_gbp {
#     label: "Total Revenue (GBP)"
#     group_label: "Revenue"
#     type: sum
#     sql: ${revenue_gbp} ;;
#     drill_fields: [detail*]
#     value_format_name: gbp
#   }
#   #}
# }
