view: treasury_vendors {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_treasury.treasury_vendors
   -- if prod -- analytics.dbt_treasury.treasury_vendors
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:08/27/24;;
## Updated date:08/27/24;;
## Description:'vendor information such as deel vendors and associated bank accounts / legal entities';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: vendor_id {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.vendor_id ;;
    description: "NetSuite Vendor"
  }

  dimension: vendor_bank_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.vendor_bank_account_id ;;
    description: "Unique identifier for the banking instructions"
  }

  dimension: deel_legal_entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.deel_legal_entity_id ;;
    description: "Reference to Deel Legal Entity linked to Vendor Credit"
  }

  dimension: creator_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.creator_id ;;
    description: "Added by"
  }

  dimension: payment_method_uuid {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payment_method_uuid ;;
    description: "UUID of the method in Payments service used when transferring money to this account"
  }

  dimension: vendor_netsuite_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.vendor_netsuite_id ;;
    description: "vendor netsuite id"
  }

  dimension: legal_entity_netsuite_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.legal_entity_netsuite_id ;;
    description: "legal entity netsuite id"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency used for the payment"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "country of vendor"
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Company name of the Vendor"
  }

  dimension: legal_name {
    type: string
    sql: ${TABLE}.legal_name ;;
    description: "legal name of vendor"
  }

  dimension: vendor_bank_account_status {
    type: string
    sql: ${TABLE}.vendor_bank_account_status ;;
    description: "vendor_bank_account_status"
  }

  dimension: vendor_status {
    type: string
    sql: ${TABLE}.vendor_status ;;
    description: "status of vendor
    active or inactive"
  }

  dimension_group: created_at {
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
    description: "created at date for vendor"
  }

  dimension_group: updated_at {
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
    description: "updated at date for vendor"
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    description: "Timestamp for fivetran sync"
  }

  dimension: payment_instructions {
    type: string
    sql: ${TABLE}.payment_instructions ;;
    description: "Bank transfer instructions"
  }

#}

}
