# view: rpt_treasury_liquidity_daily_history {
#   sql_table_name:
#   -- if dev -- dev_analytics.rpt_treasury.rpt_treasury_liquidity_daily_history
#   -- if prod -- analytics.rpt_treasury.rpt_treasury_liquidity_daily_history
#   ;;

# ##################
# #---VIEW ADMIN---#
# ##################

# #{

# ## Owner:'ANTONIN_JANMOT' ;;
# ## Created date:03/18/25;;
# ## Updated date:03/18/25;;
# ## Description:'';;

# #}

# ##################
# #---DIMENSIONS---#
# ##################

# #{

#   dimension: unique_key {
#     type: string
#     sql: ${TABLE}.unique_key ;;
#     description: "PK"
#   }

#   dimension: entity_name {
#     type: string
#     sql: ${TABLE}.entity_name ;;
#     description: "Entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
#   }

#   dimension: amount_usd {
#     type: number
#     sql: ${TABLE}.amount_usd ;;
#     description: "Amount for this given entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
#   }

#   dimension: amount_with_sign_usd {
#     type: number
#     sql: ${TABLE}.amount_with_sign_usd ;;
#     description: "Amount for this given entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
#   }

#   dimension: amount_eod_fx_usd {
#     type: number
#     sql: ${TABLE}.amount_eod_fx_usd ;;
#     description: "Amount for this given entity name using eod fx. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
#   }

#   dimension: amount_eod_fx_with_sign_usd {
#     type: number
#     sql: ${TABLE}.amount_eod_fx_with_sign_usd ;;
#     description: "Amount for this given entity with fx sign using eod fx. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
#   }

#   dimension: is_month_last_day_or_now {
#     type: yesno
#     sql: ${TABLE}.is_month_last_day_or_now ;;
#     description: "Boolean indicating if the date is the last day of month or the last date we have for this month."
#   }

#   dimension_group: date {
#     type: time
#     timeframes: [
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.date ;;
#     description: "Date of the reporting"
#   }

#   dimension_group: saved {
#     type: time
#     timeframes: [
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.saved_at ;;
#     description: "Date when the data was saved"
#   }

# #}

# }
