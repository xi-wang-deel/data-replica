include: "/looker/views/dbt_sales/base/rpt_sales_crediting_bookings.view.lkml"


view: +rpt_sales_crediting_bookings {


  dimension: crediting_role  {
    group_label: "Sales Rep"
    type: string
    sql: case when ${TABLE}.credited_owner_job_title = 'Global Workforce Consultant' then 'Expansion'
              when ${TABLE}.credited_owner_job_title = 'Account Executive' then 'New Business'
               when (${TABLE}.credited_owner_job_title in ('Head of Sales', 'Account Executive (Hybrid)', 'Country Leader')
                  or ${TABLE}.credited_owner_job_title like any ('Team Lead, %', 'Manager, %', 'Director, %'))
                  then 'Both' end
    ;;
    description: "Role defined based on the Job Title. If GWC then expansion, if AE then New Business, if other then Both, excluding non Sales roles."
  }

  dimension: audit_source {
    group_label: "Crediting Details"
    type: number
    sql: case when ${audit_file_row} is not null and ${is_audit_override} then 'My Sales'
        when ${is_audit_override} then 'Gsheet'
        else 'Not Audited' end;;
    description: "Describes if the row was audited in My Sales or in a Google Sheet."
  }


  measure: count_distinct {
    hidden: no
    type: count_distinct
    drill_fields: [detail*]
  }

  ########################
  #        SUM           #
  ########################

  measure: sum_year_1 {
    group_label: "Sum"
    type: sum
    sql: ${TABLE}.year_1 ;;
    description: "Amount planned for Year 1 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_year_2 {
    group_label: "Sum"
    type: sum
    sql: ${TABLE}.year_2 ;;
    description: "Amount planned for Year 2 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_year_3 {
    group_label: "Sum"
    type: sum
    sql: ${TABLE}.year_3 ;;
    description: "Amount planned for Year 3 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_year_4 {
    group_label: "Sum"
    type: sum
    sql: ${TABLE}.year_4 ;;
    description: "Amount planned for Year 4 in Order Form"
    value_format_name: usd
  }

  measure: sum_year_5 {
    group_label: "Sum"
    type: sum
    sql: ${TABLE}.year_5 ;;
    description: "Amount planned for Year 5 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_all_years {
    group_label: "Sum"
    label: "Sum Total Commitment Amount"
    type: sum
    sql: ifnull(${total_commitment_usd}, ifnull(${TABLE}.year_1,0) + ifnull(${TABLE}.year_2,0) + ifnull(${TABLE}.year_3,0) + ifnull(${TABLE}.year_4,0) + ifnull(${TABLE}.year_5,0)) ;;
    description: "Sum of total commitment. If null, then sum of amount planned for All 5 Years in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_total_commitment {
    hidden: yes #metric aggregated
    group_label: "Sum"
    type: sum
    sql: ${total_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Sum of Total Committed amount in Order Form"
  }

  measure: sum_incremental_commitment_usd {
    #hidden: yes
    group_label: "Sum"
    type: sum
    sql: ${incremental_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Only for Superseending Order Forms. It represents the sum of incremental amount compared with the previous Order Form."
  }

  measure: sum_prior_commitment {
    #hidden: yes
    group_label: "Sum"
    type: sum
    sql: ${prior_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "For superseding Order Forms, the sum of prior Committed amount in Order Form"
  }


  ########################
  #      AVERAGES       #
  ########################

  measure: avg_year_1 {
    group_label: "Averages"
    type: average
    sql: ${TABLE}.year_1 ;;
    description: "Amount planned for Year 1 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_year_2 {
    group_label: "Averages"
    type: average
    sql: ${TABLE}.year_2 ;;
    description: "Amount planned for Year 2 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_year_3 {
    group_label: "Averages"
    type: average
    sql: ${TABLE}.year_3 ;;
    description: "Amount planned for Year 3 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_year_4 {
    group_label: "Averages"
    type: average
    sql: ${TABLE}.year_4 ;;
    description: "Amount planned for Year 4 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_year_5 {
    group_label: "Averages"
    type: average
    sql: ${TABLE}.year_5 ;;
    description: "Amount planned for Year 5 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_all_years {
    group_label: "Averages"
    label: "Avg Total Commitment Amount"
    type: average
    sql: ifnull(${total_commitment_usd}, ifnull(${TABLE}.year_1,0) + ifnull(${TABLE}.year_2,0) + ifnull(${TABLE}.year_3,0) + ifnull(${TABLE}.year_4,0) + ifnull(${TABLE}.year_5,0)) ;;
    description: "Average of total commitment. If null, then average of the sum of amount planned for All 5 Years in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_total_commitment {
    hidden: yes #metric aggregated
    group_label: "Averages"
    type: average
    sql: ${total_commitment_usd}  ;;
    value_format_name: usd
    description: "Average of Total Committed amount in Order Form"
    drill_fields: [detail*]
  }

  measure: avg_incremental_commitment_usd {
    #hidden: yes
    group_label: "Averages"
    type: average
    sql: ${incremental_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Only for Superseending Order Forms. It represents the average of incremental amount compared with the previous Order Form."
  }

  measure: avg_prior_commitment {
    #hidden: yes
    group_label: "Averages"
    type: average
    sql: ${prior_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "For superseding Order Forms, the average of prior Committed amount in Order Form"
  }


  ########################
  #       MEDIAN         #
  ########################


  measure: median_year_1 {
    group_label: "Median"
    type: median
    sql: ${TABLE}.year_1 ;;
    description: "Amount planned for Year 1 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_year_2 {
    group_label: "Median"
    type: median
    sql: ${TABLE}.year_2 ;;
    description: "Amount planned for Year 2 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_year_3 {
    group_label: "Median"
    type: median
    sql: ${TABLE}.year_3 ;;
    description: "Amount planned for Year 3 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_year_4 {
    group_label: "Median"
    type: median
    sql: ${TABLE}.year_4 ;;
    description: "Amount planned for Year 4 in Order Form"
  }

  measure: median_year_5 {
    group_label: "Median"
    type: median
    sql: ${TABLE}.year_5 ;;
    description: "Amount planned for Year 5 in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_all_years {
    group_label: "Median"
    label: "Median Total Commitment Amount"
    type: median
    sql: ifnull(${total_commitment_usd}, ifnull(${TABLE}.year_1,0) + ifnull(${TABLE}.year_2,0) + ifnull(${TABLE}.year_3,0) + ifnull(${TABLE}.year_4,0) + ifnull(${TABLE}.year_5,0)) ;;
    description: "Median of total commitment. If null, then median of the sum of amount planned for All 5 Years in Order Form"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_incremental_commitment_usd {
    #hidden: yes
    group_label: "Median"
    type: median
    sql: ${incremental_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Median of Total Committed amount in Order Form"
  }

  measure: median_total_commitment {
    hidden: yes #metric aggregated
    group_label: "Median"
    type: median
    sql: ${total_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Only for Superseending Order Forms. It represents the median of incremental amount compared with the previous Order Form."
  }

  measure: median_prior_commitment {
    #hidden: yes
    group_label: "Median"
    type: median
    sql: ${prior_commitment_usd}  ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "For superseding Order Forms, the median of prior Committed amount in Order Form"
  }




  ########################
  #       FILTERS        #
  ########################

  filter: credited_filter {
    type: yesno
    sql: ${TABLE}.is_credited = TRUE ;;
  }

  filter: crediting_owner_type_filter {
    type: string
    sql: ${TABLE}.crediting_owner_type = 'CORE' ;;
  }

}
