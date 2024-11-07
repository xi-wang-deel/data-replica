view: client_scoring {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.client_scoring
  -- if prod -- analytics.dbt_machine_learning.client_scoring
  ;;



##################
#---VIEW ADMIN---#
##################

#{

## Owner:'KATARZYNA_DYL' ;;
## Created date:10/09/23;;
## Updated date:10/09/23;;
## Description:None;;

#}


##################
#---DIMENSIONS---#
##################

#{

dimension: organization_id {
  type: number
  sql: ${TABLE}.organization_id ;;
  description: "ID for organization."
}

dimension_group: month {
  type: time
  timeframes: [
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.month ;;
  description: "Month when the prediction was made."
}

dimension: prediction {
  type: yesno
  sql: ${TABLE}.prediction ;;
  description: "Prediction whether an organization won't pay the invoice in the next 3 months."
}

dimension: probability {
  type: string
  sql: ${TABLE}.probability ;;
  description: "Probability whether an organization won't pay the invoice in the next 3 months."
}

dimension_group: saved_at {
  type: time
  timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.saved_at ;;
  description: "Timestamp when the prediction was recorded in our database"
}

dimension: org_size_segment {
  type: string
  sql: ${TABLE}.org_size_segment ;;
}

dimension: org_industry {
  type: string
  sql: ${TABLE}.org_industry ;;
}

dimension: billing_country_code {
  type: string
  sql: ${TABLE}.billing_country_code ;;
}

dimension: total_entities {
  type: number
  sql: ${TABLE}.total_entities ;;
}

dimension: month_tenure {
  type: number
  sql: ${TABLE}.month_tenure ;;
}

dimension: total_paid_invoices {
  type: number
  sql: ${TABLE}.total_paid_invoices ;;
}

dimension: invoices_paid_3_months {
  type: number
  sql: ${TABLE}.invoice_paid_3_months ;;
}

dimension: invoices_paid_6_months {
  type: number
  sql: ${TABLE}.invoices_paid_6_months ;;
}

dimension: invoices_paid_12_months {
  type: number
  sql: ${TABLE}.invoices_paid_12_months ;;
}

dimension: total_saas_rev_usd_3_months {
  type: string
  sql: ${TABLE}.total_saas_rev_usd_3_months ;;
}

dimension: total_saas_rev_usd_6_months {
  type: string
  sql: ${TABLE}.total_saas_rev_usd_6_months ;;
}

dimension: total_saas_rev_usd_12_months {
  type: string
  sql: ${TABLE}.total_saas_rev_usd_12_months ;;
}

dimension: total_contracts {
  type: number
  sql: ${TABLE}.total_contracts ;;
}

dimension: total_teams {
  type: number
  sql: ${TABLE}.total_teams ;;
}

dimension: total_profiles {
  type: number
  sql: ${TABLE}.total_profiles ;;
}

dimension: avg_days_to_pay_invoice {
  type: number
  sql: ${TABLE}.avg_days_to_pay_invoice ;;
}

dimension: median_days_to_pay_invoice {
  type: number
  sql: ${TABLE}.median_days_to_pay_invoice ;;
}

dimension: total_overdue_invoices {
  type: number
  sql: ${TABLE}.total_overdue_invoices ;;
}

dimension: total_overdue_invoices_share {
  type: number
  sql: ${TABLE}.total_overdue_invoices_share ;;
}

dimension: avg_days_overdue_invoice {
  type: number
  sql: ${TABLE}.avg_days_overdue_invoice ;;
}

dimension: median_days_overdue_invoice {
  type: number
  sql: ${TABLE}.median_days_overdue_invoice ;;
}

dimension: total_not_paid_invoices {
  type: number
  sql: ${TABLE}.total_not_paid_invoices ;;
}

dimension: total_not_paid_invoices_share {
  type: number
  sql: ${TABLE}.total_not_paid_invoices_share ;;
}

dimension: invoices_issued_3_months {
  type: number
  sql: ${TABLE}.invoices_issued_3_months ;;
}

dimension: invoices_issued_6_months {
  type: number
  sql: ${TABLE}.invoices_issued_6_months ;;
}

dimension: invoices_issued_12_months {
  type: number
  sql: ${TABLE}.invoices_issued_12_months ;;
}

dimension: invoices_overdue_3_months {
  type: number
  sql: ${TABLE}.invoices_overdue_3_months ;;
}

dimension: invoices_overdue_6_months {
  type: number
  sql: ${TABLE}.invoices_overdue_6_months ;;
}

dimension: invoices_overdue_12_months {
  type: number
  sql: ${TABLE}.invoices_overdue_12_months ;;
}

dimension: invoices_not_paid_3_months {
  type: number
  sql: ${TABLE}.invoices_not_paid_3_months ;;
}

dimension: invoices_not_paid_6_months {
  type: number
  sql: ${TABLE}.invoices_not_paid_6_months ;;
}

dimension: invoices_not_paid_12_months {
  type: number
  sql: ${TABLE}.invoices_not_paid_12_months ;;
}

dimension: invoices_overdue_3_months_share {
  type: number
  sql: ${TABLE}.invoices_overdue_3_months_share ;;
}

dimension: invoices_overdue_6_months_share {
  type: number
  sql: ${TABLE}.invoices_overdue_6_months_share ;;
}

dimension: invoices_overdue_12_months_share {
  type: number
  sql: ${TABLE}.invoices_overdue_12_months_share ;;
}

dimension: invoices_not_paid_3_months_share {
  type: number
  sql: ${TABLE}.invoices_not_paid_3_months_share ;;
}

dimension: invoices_not_paid_6_months_share {
  type: number
  sql: ${TABLE}.invoices_not_paid_6_months_share ;;
}

dimension: invoices_not_paid_12_months_share {
  type: number
  sql: ${TABLE}.invoices_not_paid_12_months_share ;;
}

dimension: target_not_paid_invoices_3_month {
  type: yesno
  sql: ${TABLE}.target_not_paid_invoices_3_month ;;
}

dimension: is_prediction_correct {
  type: yesno
  sql: ${prediction}=${target_not_paid_invoices_3_month} ;;
  description: "Is machine learning prediction correct? Data available 3 months after prediction."
}

#}

##################
#----MEASURES----#
##################

#{

measure: count {
  hidden: no
  type: count
}

## predictions measures

measure: count_correct_predictions {
  type: sum
  sql: case when ${is_prediction_correct} then 1 else 0 end;;
}

measure: count_wrong_predictions {
  type: sum
  sql: case when not ${is_prediction_correct} then 1 else 0 end;;
}

measure: count_positive {
  type: sum
  sql: case when ${prediction} then 1 else 0 end;;
}

measure: count_true_positive {
  type: sum
  sql: case when ${prediction} and ${is_prediction_correct} then 1 else 0 end;;
}

measure: count_false_positive {
  type: sum
  sql: case when ${prediction} and not ${is_prediction_correct} then 1 else 0 end;;
}

  measure: count_negative {
    type: sum
    sql: case when not ${prediction} then 1 else 0 end;;
  }

measure: count_true_negative {
  type: sum
  sql: case when not ${prediction} and ${is_prediction_correct} then 1 else 0 end;;
}

measure: count_false_negative {
  type: sum
  sql: case when not ${prediction} and not ${is_prediction_correct} then 1 else 0 end;;
}

measure: accuracy {
  type: number
  value_format_name: percent_2
  sql: ${count_correct_predictions}/NULLIF(${count},0) ;;
}

measure: precision {
  type: number
  value_format_name: percent_2
  sql: ${count_true_positive}/NULLIF(${count_positive},0) ;;
}

measure: recall {
  type: number
  value_format_name: percent_2
  sql: ${count_true_positive}/NULLIF((${count_true_positive} + ${count_false_negative}),0);;
}

measure: ratio_positive {
  type: number
  value_format_name: percent_2
  sql: ${count_positive}/NULLIF(${count},0) ;;
}

measure: avg_probability {
  type: average
  value_format_name: decimal_2
  sql: ${probability} ;;
}

measure: median_probability {
  type: median
  sql: ${probability} ;;
}


## target measures

measure: count_real_positive {
  type: sum
  sql: case when ${target_not_paid_invoices_3_month} then 1 else 0 end;;
}

measure: count_real_negative {
  type: sum
  sql: case when not ${target_not_paid_invoices_3_month} then 1 else 0 end;;
}

measure: ratio_real_positive {
  type: number
  value_format_name: percent_2
  sql: ${count_real_positive}/NULLIF(${count},0) ;;
}


## features measures

measure: avg_total_entities {
  type: average
  sql: ${total_entities} ;;
}

measure: avg_month_tenure {
  type: average
  value_format_name: decimal_2
  sql: ${month_tenure} ;;
}

measure: sum_total_paid_invoices {
  type: sum
  sql: ${total_paid_invoices} ;;
}

measure: avg_total_paid_invoices {
  type: average
  value_format_name: decimal_2
  sql: ${total_paid_invoices} ;;
}

measure: sum_invoice_paid_3_months {
  type: sum
  sql: ${invoices_paid_3_months} ;;
}

measure: avg_invoice_paid_3_months {
  type: average
  value_format_name: decimal_2
  sql: ${invoices_paid_3_months} ;;
}

measure: sum_invoice_paid_6_months {
  type: sum
  sql: ${invoices_paid_6_months} ;;
}

measure: avg_invoice_paid_6_months {
  type: average
  value_format_name: decimal_2
  sql: ${invoices_paid_6_months} ;;
}

measure: sum_total_overdue_invoices {
  type: sum
  sql: ${total_overdue_invoices} ;;
}

measure: avg_total_overdue_invoices {
  type: average
  value_format_name: decimal_2
  sql: ${total_overdue_invoices} ;;
}

measure: sum_invoice_overdue_3_months {
  type: sum
  sql: ${invoices_overdue_3_months} ;;
}

measure: avg_invoice_overdue_3_months {
  type: average
  value_format_name: decimal_2
  sql: ${invoices_overdue_3_months} ;;
}

measure: sum_invoice_overdue_6_months {
  type: sum
  sql: ${invoices_overdue_6_months} ;;
}

measure: avg_invoice_overdue_6_months {
  type: average
  value_format_name: decimal_2
  sql: ${invoices_overdue_6_months} ;;
}

measure: sum_total_not_paid_invoices {
  type: sum
  sql: ${total_not_paid_invoices} ;;
}

measure: avg_total_not_paid_invoices {
  type: average
  value_format_name: decimal_2
  sql: ${total_not_paid_invoices} ;;
}

measure: sum_invoice_not_paid_3_months {
  type: sum
  sql: ${invoices_not_paid_3_months} ;;
}

measure: avg_invoice_not_paid_3_months {
  type: average
  value_format_name: decimal_2
  sql: ${invoices_not_paid_3_months} ;;
}

measure: sum_invoice_not_paid_6_months {
  type: sum
  sql: ${invoices_not_paid_6_months} ;;
}

measure: avg_invoice_not_paid_6_months {
  type: average
  value_format_name: decimal_2
  sql: ${invoices_not_paid_6_months} ;;
}

measure: sum_total_saas_rev_usd_3_months {
  type: sum
  sql: ${total_saas_rev_usd_3_months} ;;
}

measure: avg_total_saas_rev_usd_3_months {
  type: average
  value_format_name: decimal_2
  sql: ${total_saas_rev_usd_3_months} ;;
}

measure: sum_total_saas_rev_usd_6_months {
  type: sum
  sql: ${total_saas_rev_usd_6_months} ;;
}

measure: avg_total_saas_rev_usd_6_months {
  type: average
  value_format_name: decimal_2
  sql: ${total_saas_rev_usd_6_months} ;;
}

measure: sum_total_saas_rev_usd_12_months {
  type: sum
  sql: ${total_saas_rev_usd_12_months} ;;
}

measure: avg_total_saas_rev_usd_12_months {
  type: average
  value_format_name: decimal_2
  sql: ${total_saas_rev_usd_12_months} ;;
}

measure: sum_total_contracts {
  type: sum
  sql: ${total_contracts} ;;
}

measure: sum_total_teams {
  type: sum
  sql: ${total_teams} ;;
}

measure: sum_total_profiles {
  type: sum
  sql: ${total_profiles} ;;
}
#}

}
