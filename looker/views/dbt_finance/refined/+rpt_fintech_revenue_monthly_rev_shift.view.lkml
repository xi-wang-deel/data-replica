include: "/looker/views/dbt_finance/base/rpt_fintech_revenue_monthly_rev_shift.view.lkml"
view: +rpt_fintech_revenue_monthly_rev_shift {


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

  dimension: is_revenue_shift {
    type: yesno
    group_label: " Boolean"
    description: "revenue_shift_type = 'Revenue shift'"
    sql: ${revenue_shift_type} = 'revenue_shift' ;;
  }

  dimension: is_not_paid {
    type: yesno
    group_label: " Boolean"
    description: "revenue_shift_type = 'not_paid'"
    sql: ${revenue_shift_type} = 'not_paid' ;;
  }

  dimension: shift_amount_usd {
    type: number
    hidden: yes
    description: "Used to calculate the net amount, calculate the issued shift as negative"
    sql:
      case
        when ${type} = 'issued' then ${amount_usd} * -1
        else ${amount_usd}
      end
    ;;
  }

  dimension: shift_fx_payin_spread_usd {
    type: number
    hidden: yes
    description: "Used to calculate the net amount, calculate the issued shift as negative"
    sql:
      case
        when ${type} = 'issued' then ${fx_payin_spread_usd} * -1
        else ${fx_payin_spread_usd}
      end
    ;;
  }

  dimension: month_diff_bucket {
    type: string
    group_label: " Month Diff"
    sql:
      case
        when ${month_diff} = 0 then '0'
        when ${month_diff} = 1 then '1'
        when ${month_diff} < 5 then '2 - 4'
        else '5+'
      end
        ;;
    description: "Month diff bucket"
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_amount_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${amount_usd} ;;
    description: "Sum amount_usd"
  }

  measure: net_amount_usd_paid {
    type: sum
    group_label: "Amount USD"
    label: "Amount USD (Paid)"
    value_format_name: decimal_2
    sql: iff(${is_not_paid} = 'No', ${shift_amount_usd}, 0);;
    description: "Sum amount_usd, where the invoice is paid"
  }

  measure: net_amount_usd {
    type: sum
    group_label: "Amount USD"
    label: "Amount USD (Paid + Not paid)"
    value_format_name: decimal_2
    sql: ${shift_amount_usd};;
    description: "Sum amount_usd, paid + not paid (pendind and processing)"
  }

  measure: shift_from_amount_usd {
    type: sum
    group_label: "Amount USD"
    label: "Amount USD (Issued | Shifted | Paid)"
    value_format_name: decimal_2
    sql: iff(${type} = 'issued' and ${is_revenue_shift} = 'Yes', ${shift_amount_usd}, 0);;
    description: "Sum amount_usd, where type = 'issued' and is_revenue_shift = Yes"
  }

  measure: not_paid_shift_from_amount_usd {
    type: sum
    group_label: "Amount USD"
    label: "Amount USD (Issued | Shifted | Not Paid)"
    value_format_name: decimal_2
    sql: iff(${type} = 'issued' and ${is_not_paid} = 'Yes', ${shift_amount_usd}, 0);;
    description: "Sum amount_usd, where type = 'issued' and is_revenue_shift = Yes, and invoice is not paid"
  }

  measure: paid_at_amount_usd {
    type: sum
    group_label: "Amount USD"
    label: "Amount USD (Paid | Shifted)"
    value_format_name: decimal_2
    sql: iff(${type} = 'paid' and ${is_revenue_shift} = 'Yes', ${shift_amount_usd}, 0);;
    description: "Sum amount_usd, where type = 'paid' and is_revenue_shift = Yes"
  }

  measure: total_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD"
    value_format_name: currency_value_format
    sql: ${fx_payin_spread_usd} ;;
    description: "Sum fx_payin_spread_usd"
  }
  measure: total_paid_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Paid)"
    value_format_name: currency_value_format
    sql: iff(${type} = 'paid', ${fx_payin_spread_usd}, 0);;
    description: "Sum fx_payin_spread_usd, where  type = 'paid' "
  }
  measure: net_fx_payin_spread_usd_paid {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "Net FX Pay-in spread USD (Paid)"
    value_format_name: decimal_2
    sql: ${shift_fx_payin_spread_usd};;
    filters: [is_revenue_shift: "Yes", is_not_paid: "No"]
    description: "Sum fx_payin_spread_usd, where is_revenue_shift = Yes and invoice is paid"
  }
  measure: net_fx_payin_spread_usd_not_paid {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "Net FX Pay-in spread USD (Not Paid)"
    value_format_name: decimal_2
    sql: ${shift_fx_payin_spread_usd};;
    filters: [is_not_paid: "Yes"]
    description: "Sum fx_payin_spread_usd, where is_revenue_shift = Yes and invoice is not paid (status = pending)"
  }
  measure: net_fx_payin_spread_usd {
    type: number
    group_label: "FX pay-in spread USD"
    label: "Net FX Pay-in spread USD (Paid + Not Paid)"
    value_format_name: decimal_2
    sql: ${net_fx_payin_spread_usd_paid} + ${net_fx_payin_spread_usd_not_paid};;
    description: "Sum fx_payin_spread_usd, where is_revenue_shift = Yes"
  }

  measure: pct_net_fx_payin_spread_usd {
    type: number
    label: "% FX Pay-in spread USD (net / total)"
    group_label: "FX pay-in spread USD"
    value_format_name: percent_2
    sql: div0(${net_fx_payin_spread_usd}, ${total_paid_fx_payin_spread_usd});;
    description: "net_fx_payin_spread_usd / total_fx_payin_spread_usd"
  }

  measure: shift_from_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Issued | Shifted | Paid)"
    value_format_name: decimal_2
    sql: iff(${type} = 'issued' and ${is_revenue_shift} = 'Yes', ${shift_fx_payin_spread_usd}, 0);;
    description: "Sum fx_payin_spread_usd, where type = 'issued' and is_revenue_shift = Yes"
  }

  measure: not_paid_shift_from_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Issued | Shifted | Not Paid)"
    value_format_name: decimal_2
    sql: iff(${type} = 'issued' and ${is_not_paid} = 'Yes', ${shift_fx_payin_spread_usd}, 0);;
    description: "Sum fx_payin_spread_usd, where type = 'issued' and is_revenue_shift = Yes and invoice is not paid (processing)"
  }

  measure: paid_at_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Paid | Shifted)"
    value_format_name: decimal_2
    sql: iff(${type} = 'paid' and ${is_revenue_shift} = 'Yes', ${shift_fx_payin_spread_usd}, 0);;
    description: "Sum fx_payin_spread_usd, where type = 'paid' and is_revenue_shift = Yes"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
