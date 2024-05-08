include: "/looker/views/dbt_treasury/base/fact_treasury_missing_balances.view.lkml"

view: +fact_treasury_missing_balances {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-24
## Updated date: 2024-01-24


##################
#---PARAMETERS---#
##################

#{
  set: detail {
    fields: [
      balance_creation_status,
      balance_creation_status_agg,
      balance_id,
      balance_usd,
      creator_type,
      currency,
      delayed_date,
      financial_account_id,
      has_missing_balance
    ]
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

  dimension: balance_creation_status {}

  dimension: balance_id_financial_account_id_date {
    type: string
    group_label: "IDs"
    primary_key: yes
    hidden: yes
    sql: concat(coalesce(${balance_id},0), coalesce(${financial_account_id},0), ${delayed_date}) ;;
  }

  dimension: diff_ref_date_and_current_date{
    type: number
    group_label: "Calculated Fields"
    label: "Diff: Ref Date - Current Date"
    description: "difference between the ref_date and the current date"
    sql: datediff(day, ${ref_date}, current_date()) ;;
  }

  dimension: is_missing_balance {
    type: yesno
    group_label: "Booelans"
    description: "Balances missing"
    sql: iff(${balance_creation_status} = 'missing_balance',true,false) ;;
  }

  dimension: is_late_balance {
    type: yesno
    group_label: "Booelans"
    description: "Balances created 7 or more days after the balance date"
    sql: iff(${balance_creation_status} = 'balance_created_after_reference_date_after_7_or_more_days',true,false) ;;
  }

  dimension: is_missing_or_late_balance {
    type: yesno
    group_label: "Booelans"
    description: "Balances missing or created 7 or more days after the balance date"
    sql: iff(${balance_creation_status} = 'missing_balance' or ${balance_creation_status} = 'balance_created_after_reference_date_after_7_or_more_days',true,false) ;;
  }

  dimension: is_on_time_balance {
    type: yesno
    group_label: "Booelans"
    description: "Balance created on time"
    sql: iff(${balance_creation_status} != 'missing_balance' and ${balance_creation_status} != 'balance_created_after_reference_date_after_7_or_more_days',true,false) ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count {
    type: count_distinct
    sql: ${balance_id_financial_account_id_date} ;;
    drill_fields: [detail*]
  }

  measure: total_balance_usd {
    type: sum
    group_label: "Financial"
    description: "Sum of balance USD"
    sql: ${balance_usd} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
  }

  measure: total_missing_or_late_balances {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of missing or late balances"
    sql: iff(${is_missing_or_late_balance} = 'Yes',${balance_id_financial_account_id_date},null) ;;
    drill_fields: [detail*]
  }

  measure: total_missing_balances {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of missing balances"
    sql: iff(${is_missing_balance} = 'Yes',${balance_id_financial_account_id_date},null) ;;
    drill_fields: [detail*]
  }

  measure: total_late_balances {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of late balances"
    sql: iff(${is_late_balance} = 'Yes',${balance_id_financial_account_id_date},null) ;;
    drill_fields: [detail*]
  }

  measure: total_on_time_balances {
    type: number
    group_label: "Count of balances"
    description: "Total - Total_missing_or_late_balances"
    sql: ${count} - ${total_missing_or_late_balances};;
    drill_fields: [detail*]
  }

  measure: percentage_missing_or_late_balances {
    type: number
    description: "total_missing_or_late_balances / Total"
    value_format_name: percent_0
    sql: DIV0(${total_missing_or_late_balances},${count});;
    drill_fields: [detail*]
  }

  measure: count_fin_accounts_without_system_upload {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of accounts without at least one creator_type = 'System'"
    sql: iff(${has_system_creator_type}=true,null,${financial_account_id});;
    drill_fields: [detail*]
  }

  measure: count_distinct_financial_account_id {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of accounts without at least one creator_type = 'System'"
    sql: ${financial_account_id};;
    drill_fields: [detail*]
  }

  measure: percentage_fin_accounts_without_system_upload {
    type: number
    description: "count_fin_accounts_without_system_upload / count_distinct_financial_account_id"
    value_format_name: percent_0
    sql: DIV0(${count_fin_accounts_without_system_upload},${count_distinct_financial_account_id});;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
