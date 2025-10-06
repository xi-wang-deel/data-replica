view: dim_admin_profile_eor_contracts {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_admin_profile_eor_contracts
   -- if prod -- analytics.ops.dim_admin_profile_eor_contracts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:02/13/25;;
## Updated date:02/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique key of the model; combination of eor_contract_id and admin_profile_id"
  }

  dimension: admin_profile_id {
    type: string
    sql: ${TABLE}.admin_profile_id ;;
    description: "Unique ID of the admin profile"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Unique ID of the user linked to the admin profile"
  }

  dimension: eor_contract_id {
    type: string
    sql: ${TABLE}.eor_contract_id ;;
    description: "Unique ID of the EOR contract"
  }

  dimension: admin_profile_full_name {
    type: string
    sql: ${TABLE}.admin_profile_full_name ;;
    description: "Full name of the admin profile"
  }

  dimension: admin_profile_email {
    type: string
    sql: ${TABLE}.admin_profile_email ;;
    description: "Deel email of the admin profile"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "Country where the contract is legally based (employment country).
    IC contracts will show tax residency country as a proxy as they don't have this concept."
  }

  dimension: is_contract_active {
    type: yesno
    sql: ${TABLE}.is_contract_active ;;
    description: "Boolean showing whether the contract is currently active or not
    Activity rules:
    https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
  }

  dimension_group: contract_created_at {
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
    sql: ${TABLE}.contract_created_at ;;
    description: "Contract creation timestamp"
  }

  dimension_group: contract_activated_at {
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
    sql: ${TABLE}.contract_activated_at ;;
    description: "Date when the contract got activated. Activity is defined by each product vertical for each contract type and can vary depending on the
    contract type concerned.
    Activity rules:
    https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
  }

#}

#}

#################
#--- MEASURES---#
#################

#{
  measure: count_tasks {
    type: count
    description: "The number of entries"
    value_format_name: decimal_0
  }
}
#}
