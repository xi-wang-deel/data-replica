view: rpt_payroll_okrs_incorrect_profiles_created {
label: "rpt_payroll_okrs_incorrect_profiles_created"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_okrs_incorrect_profiles_created
   -- if prod -- analytics.rpt_payroll.rpt_payroll_okrs_incorrect_profiles_created
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Isabel Rojas ;;
## Created date: 06/09/25;;
## Updated date: 06/09/25;;
## Description: 'This table provides interim reporting on incorrect HRIS profiles created in place of Payroll Connect profiles, in support of the Payroll Lifecycle Q2 OKRs';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_oid {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
    description: "Hashed ID for the contract, used on Deel Platform. Unique identifier of the contract and FK to other tables"
  }

  dimension: client_legal_entity_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
    description: "This is the legal entity id that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types"
  }

  dimension: is_contract_deleted {
    group_label: "Contract Related Fields"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_DELETED" ;;
    description: "Flag to identify if the contract was deleted off platfrom"
  }

  dimension_group: contract_created {
    group_label: "Contract Creation Timeframes"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONTRACT_CREATED_AT" ;;
    description: "Timestamp of contract creation"
  }

  dimension_group: contract_deleted {
    group_label: "Contract Deletion Timeframes"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONTRACT_DELETED_AT" ;;
    description: "Timestamp of contract deletion"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_hris_contracts {
    type: count_distinct
    label: "Number of HRIS Contracts linked to PC Entities"
    sql: ${contract_oid},0 ;;
    description: "Number of HRIS Contracts linked to Payroll Connect Entities"
    drill_fields: [contract_oid]
  }

  measure: count_hris_deleted_contracts {
    type: count_distinct
    label: "Number of HRIS Deleted Contracts linked to PC Entities"
    sql: ${contract_oid} ;;
    description: "Number of HRIS Deleted Contracts linked to Payroll Connect Entities"
    filters: [is_contract_deleted: "TRUE"]
    drill_fields: [contract_oid]
  }

  measure: count_hris_not_deleted_contracts {
    type: count_distinct
    label: "Number of HRIS Contracts (not deleted) linked to PC Entities"
    sql: ${contract_oid} ;;
    description: "Number of HRIS not deleted Contracts linked to Payroll Connect Entities"
    filters: [is_contract_deleted: "FALSE"]
    drill_fields: [contract_oid]
  }

#}
}
