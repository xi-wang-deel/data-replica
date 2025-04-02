view: shield_au_taxes_hourly_reports {
  sql_table_name:
   -- if dev -- dev_analytics.shield.shield_au_taxes_hourly_reports
   -- if prod -- analytics.shield.shield_au_taxes_hourly_reports
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:04/02/25;;
## Updated date:04/02/25;;
## Description:'This table contains Contractor of Record AU tax data on the granularity of the tax id (taxable event per worker)';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: shield_au_tax_id {
    group_label: "IDs"
    primary_key: yes
    type: number
    sql: ${TABLE}.shield_au_tax_id ;;
    description: "PK of the table"
  }

  dimension: hourly_report_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.hourly_report_id ;;
    description: "Reference to the hourly_report table"
  }

  dimension: prt_amount {
    group_label: "COR AU Tax info"
    type: number
    sql: ${TABLE}.prt_amount ;;
    description: "Reflect an amount of the Payroll taxes if it applicable"
  }

  dimension: super_amount {
    group_label: "COR AU Tax info"
    type: number
    sql: ${TABLE}.super_amount ;;
    description: "Reflect an amount of the Superannuation taxes if it applicable"
  }

  dimension: total_contractor_payment {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.total_contractor_payment ;;
    description: "Total contractor payment from hourly report"
  }

  dimension: other {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.other ;;
    description: "One off payments, offcycle, severance, signing_bonus etc."
  }

  dimension: work {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.work ;;
    description: "Work amount where type in work, task, pro_rata, milestone"
  }

  dimension: expenses {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.expenses ;;
    description: ""
  }

  dimension: bonuses {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.bonuses ;;
    description: "Bonus amount"
  }

  dimension: commissions {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.commissions ;;
    description: "Commission amount"
  }

  dimension: deduction {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.deduction ;;
    description: "Deduction amount"
  }

  dimension: overtime {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.overtime ;;
    description: "Overtime payment amount"
  }

  dimension: vat {
    group_label: "COR AU Worker payment info"
    type: number
    sql: ${TABLE}.vat ;;
    description: "VAT amount"
  }

  dimension_group: created_at {
    group_label: "COR AU Tax dates"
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of record creation"
  }

  dimension_group: updated_at {
    group_label: "COR AU Tax dates"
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp of record update"
  }

#}

}
