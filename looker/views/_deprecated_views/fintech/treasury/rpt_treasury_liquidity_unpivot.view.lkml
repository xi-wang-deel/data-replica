# view: rpt_treasury_liquidity_unpivot {
#   sql_table_name:
#   -- if dev -- dev_analytics.rpt_treasury.rpt_treasury_liquidity_unpivot
#   -- if prod -- analytics.rpt_treasury.rpt_treasury_liquidity_unpivot
#   ;;
# ##################
# #---VIEW ADMIN---#
# ##################
# #{
# ## Owner:'ANTONIN_JANMOT' ;;
# ## Created date:10/25/24;;
# ## Updated date:10/25/24;;
# ## Description:'';;
# #}
# ##################
# #---DIMENSIONS---#
# ##################
# #{
#     dimension: entity_name {
#       type: string
#       sql: ${TABLE}.entity_name ;;
#       description: "Entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
#     }
#     dimension_group: month {
#       type: time
#       timeframes: [
#         month,
#         quarter,
#         year
#       ]
#       sql: ${TABLE}.month ;;
#       description: "Month of the reporting"
#     }
# #}
#   }
