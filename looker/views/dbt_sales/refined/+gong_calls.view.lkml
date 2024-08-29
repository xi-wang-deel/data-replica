include: "/looker/views/dbt_sales/base/gong_calls.view.lkml"


view: +gong_calls {

  dimension: opportunity_stage_sorted {
    label: "Opportunity Stage Sorted"
    type: string
    sql:
    CASE
    WHEN ${gong_calls.min_stage_name} = 'Pre-Qualification' THEN '0.Pre-Qualification'
    WHEN ${gong_calls.min_stage_name} = 'Sales Qualified' THEN '1.Sales Qualified'
    WHEN ${gong_calls.min_stage_name} = 'Evaluation' THEN '2.Evaluation'
    WHEN ${gong_calls.min_stage_name} = 'Proposal \\ Negotiation' THEN '3.Proposal \\ Negotiation'
    WHEN ${gong_calls.min_stage_name} = 'Mutual Agreement' THEN '4.Mutual Agreement'
    WHEN ${gong_calls.min_stage_name} = 'Onboarding' THEN '5.Onboarding'
    WHEN ${gong_calls.min_stage_name} = 'Closed Won' THEN '6.Closed Won'
    WHEN ${gong_calls.min_stage_name} = 'Closed Lost' THEN '7.Closed Lost'
    WHEN ${gong_calls.min_stage_name} is null THEN '9.No Opportunity'
    ELSE '8.Unqualified'
    END ;;
  }

  dimension: primary_product_grouped {
    label: "Primary Product Group"
    description: "Group of Primary Product Codes that are related with the same product. Example: IC and Shield are grouped to Contractor"
    type: string
    sql:
    CASE
    WHEN ${primary_product_code} in ('ic','shd') then 'contractor'
    else ${primary_product_code}
    END ;;
  }

  dimension: primary_sales_time_talking{
    label: "Total Primary Sales Time Talking"
    type: number
    sql: ${primary_sales_user_proportion_time_talking} * ${call_duration_seconds};;
  }

  dimension: primary_non_sales_time_talking{
    label: "Total Primary Non Sales Time Talking"
    type: number
    sql: ${primary_non_sales_user_proportion_time_talking} * ${call_duration_seconds};;
  }

  measure: count_distinct_call {
    group_label: "Count"
    label: "Count distinct of Call ID"
    type: count_distinct
    sql: ${call_id}  ;;
    value_format_name: decimal_0
  }

  measure: count_distinct_opportunity {
    group_label: "Count"
    label: "Count distinct of Opportunity ID"
    type: count_distinct
    sql: ${opportunity_id}  ;;
    value_format_name: decimal_0
  }


  measure: sum_total_attendees{
    group_label: "Sum"
    label: "Sum of Total Attendees"
    type: sum
    sql: ${total_attendees} ;;
    value_format_name: decimal_0
  }

  measure: sum_total_deel_attendees{
    group_label: "Sum"
    label: "Sum of Total Deel Attendees"
    type: sum
    sql: ${total_deel_attendees} ;;
    value_format_name: decimal_0
  }

  measure: avg_total_attendees{
    group_label: "Averages"
    label: "Average of Total Attendees"
    type: average
    sql: ${total_attendees} ;;
    value_format_name: decimal_2
  }

  measure: avg_total_deel_attendees{
    group_label: "Averages"
    label: "Average of Total Deel Attendees"
    type: average
    sql: ${total_deel_attendees} ;;
    value_format_name: decimal_2
  }

  measure: sum_product_mentions{
    group_label: "Sum"
    label: "Sum of Product Mentions"
    type: sum
    sql: ${total_product_mentions} ;;
    value_format_name: decimal_0
  }

  measure: avg_product_mentions{
    group_label: "Averages"
    label: "Average of Product Mentions"
    type: average
    sql: ${total_product_mentions} ;;
    value_format_name: decimal_2
  }

  measure: sum_primary_sales_time_talking{
    group_label: "Sum"
    label: "Sum of Total Primary Sales Time Talking"
    type: sum
    sql: ${primary_sales_time_talking} ;;
    value_format_name: decimal_0
  }

  measure: sum_primary_non_sales_time_talking{
    group_label: "Sum"
    label: "Sum of Total Primary Non Sales Time Talking"
    type: sum
    sql: ${primary_non_sales_time_talking} ;;
    value_format_name: decimal_0
  }

  measure: sum_call_duration{
    group_label: "Sum"
    label: "Sum of Total Call Duration in seconds"
    type: sum
    sql: ${call_duration_seconds} ;;
    value_format_name: decimal_0
  }

  measure: avg_primary_sales_time_talking{
    group_label: "Averages"
    label: "Averages of Total Primary Sales Time Talking"
    type: average
    sql: ${primary_sales_time_talking} ;;
    value_format_name: decimal_2
  }

  measure: avg_primary_non_sales_time_talking{
    group_label: "Averages"
    label: "Averages of Total Primary Non Sales Time Talking"
    type: average
    sql: ${primary_non_sales_time_talking} ;;
    value_format_name: decimal_2
  }

  measure: avg_pct_primary_sales_time_talking{
    group_label: "Averages"
    label: "Averages Percent Primary Sales Time Talking"
    type: average
    sql: ${primary_sales_user_proportion_time_talking} ;;
    value_format_name: decimal_2
  }

  measure: avg_pct_primary_non_sales_time_talking{
    group_label: "Averages"
    label: "Averages Percent Primary Non Sales Time Talking"
    type: average
    sql: ${primary_non_sales_user_proportion_time_talking} ;;
    value_format_name: decimal_2
  }

  measure: avg_call_duration{
    group_label: "Averages"
    label: "Averages of Total Call Duration in seconds"
    type: average
    sql: ${call_duration_seconds} ;;
    value_format_name: decimal_2
  }
}
