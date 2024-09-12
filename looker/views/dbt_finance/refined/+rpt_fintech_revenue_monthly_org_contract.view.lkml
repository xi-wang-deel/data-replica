include: "/looker/views/dbt_finance/base/rpt_fintech_revenue_monthly_org_contract.view.lkml"
view: +rpt_fintech_revenue_monthly_org_contract {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date:09/04/24;;
## Updated date:09/04/24;;


##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }


  parameter: item_parameter {
    type: string
    label: "Parameter: Item to track"
    allowed_value: { value: "Organization Revenue Type" }
    allowed_value: { value: "Contract Aggregation" }
    default_value: "Contract Aggregation"
  }

  dimension: item_dynamic {
    type: string
    sql:
      case
        when {% parameter item_parameter %} = 'Organization Revenue Type' then ${revenue_type}
        when {% parameter item_parameter %} = 'Contract Aggregation' then ${contract_aggregation}
      end ;;
    description: "Dimension controlled by parameter item_parameter"
  }
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: month_filter {
    type: string
    sql: substr(${ref_month}, 0, 7) ;;
  }

  dimension: fx_revenue_diff_type {
    type: string
    description: "Categorize if the MoM FX revenue diff is zero, positive or negative"
    sql:
        case
          when ${fx_revenue_diff_usd} > 0 then 'Positive FX Revenue Diff'
          when ${fx_revenue_diff_usd} = 0 then 'Zero FX Revenue Diff'
          when ${fx_revenue_diff_usd} < 0 then 'Negative FX Revenue Diff'
        end ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of organization_id"
    value_format_name: decimal_0
  }


  measure: total_gmv_usd {
    type: sum
    sql: ${gmv_usd} ;;
    group_label: " FX Month USD"
    description: "Sum of invoice amount, in USD"
    value_format_name: currency_value_format
  }

  measure: total_fx_payin_spread_usd {
    type: sum
    sql: ${fx_payin_spread_usd} ;;
    group_label: " FX Month USD"
    description: "Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
    value_format_name: currency_value_format
  }

  measure: total_fx_gmv_usd {
    type: sum
    group_label: " FX Month USD"
    value_format_name: currency_value_format
    sql: ${fx_gmv_usd} ;;
    description: "Sum of child invoice amount where the currency <> gmv_currency"
  }

  measure: ratio_fx_gmv {
    type: number
    group_label: " FX Month USD"
    value_format_name: percent_2
    sql: div0(${total_fx_gmv_usd}, ${total_gmv_usd});;
    description: "Reference month ratio between GMV and FX GMV"
  }

  measure: ratio_fx_revenue_fx_gmv {
    type: number
    group_label: " FX Month USD"
    value_format_name: percent_2
    sql: div0(${total_fx_payin_spread_usd}, ${total_fx_gmv_usd}) ;;
    description: "Reference month ratio between FX GMV and FX revenue"
  }

  measure: total_previous_gmv_usd {
    type: sum
    group_label: " FX Previous Month USD"
    value_format_name: currency_value_format
    sql: ${previous_gmv_usd} ;;
    description: "Previous month GMV, in USD"
  }

  measure: total_previous_fx_payin_spread_usd {
    type: sum
    group_label: " FX Previous Month USD"
    value_format_name: currency_value_format
    sql: ${previous_fx_payin_spread_usd} ;;
    description: "Previous month FX pay-in spread, in USD"
  }

  measure: total_previous_fx_gmv_usd {
    type: sum
    group_label: " FX Previous Month USD"
    value_format_name: currency_value_format
    sql: ${previous_fx_gmv_usd} ;;
    description: "Previous month FX GMV, in USD"
  }

  measure: total_fx_revenue_diff_usd {
    type: sum
    group_label: " FX Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_revenue_diff_usd} ;;
    description: "FX spread revenue MoM difference"
  }

  measure: total_hypothetical_gmv_usd {
    type: sum
    group_label: " FX Month USD"
    value_format_name: currency_value_format
    sql: ${hypothetical_gmv_usd} ;;
    description: "Reference month GMV, if it had the same FX GMV and FX spread as the previous month"
  }

  measure: total_fx_impact_gmv_usd {
    type: sum
    group_label: " FX Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_impact_gmv_usd} ;;
    description: "Impact on revenue if the reference month had previous month GMV"
  }

  measure: total_fx_impact_fx_gmv_usd {
    type: sum
    group_label: " FX Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_impact_fx_gmv_usd} ;;
    description: "Impact on revenue if the reference month had previous month 'FX GMV / GMV'"
  }

  measure: total_fx_impact_fx_revenue_usd {
    type: sum
    group_label: " FX Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_impact_fx_revenue_usd} ;;
    description: "Impact on revenue if the reference month had previous month 'FX GMV / FX Spread revenue'"
  }

  measure: total_fx_residual_usd {
    type: sum
    group_label: " FX Revenue Impact USD"
    value_format_name: currency_value_format
    sql: ${fx_residual_usd} ;;
    description: "Difference due of 'revenue_diff + impact_gmv + impact_fx_gmv_ratio + impact_revenue_fx_ratio'"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
