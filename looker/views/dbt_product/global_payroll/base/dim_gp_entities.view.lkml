view: dim_gp_entities {
  sql_table_name: "DBT_PRODUCT"."DIM_GP_ENTITIES"
    ;;

  dimension: payroll_legal_entity_id {
    group_label: "ID"
    description: "Table PK. It is the ID of the entity"
    primary_key: yes
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: icp_id {
    group_label: "ID"
    description: "FK for ICP models"
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: organization_id {
    group_label: "ID"
    description: "FK for dim organization models. It is the organization ID which could contains multiples entities ID"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: country_code {
    group_label: "Entity Information"
    description: "Country code for where entity is based"
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }


  dimension: cycle_type {
    group_label: "Entity Information"
    description: "It is the payroll cycle configured for the entity. It can be MONTHLY, BIMONTHLY and BIWEEKLY"
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
  }

  dimension: is_payroll_entity_active {
    group_label: "Entity Information"
    description: "Boolean flag from employment table to identify if entity is active"
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_ACTIVE" ;;
  }

  dimension: is_payroll_entity_setting_active {
    group_label: "Entity Information"
    description: "Boolean flag from payroll settings to identify if payroll entity is active"
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }

  dimension: is_soft_gp_enabled {
    group_label: "Entity Information"
    description: "Boolean flag to identify if the entity enabled Deel Payroll Connect that allows to use of an external payroll provider to manage payroll"
    type: yesno
    sql: ${TABLE}."IS_SOFT_GP_ENABLED" ;;
  }

  dimension: has_embedded_payroll_enabled {
    group_label: "Entity Information"
    description: "Boolean flag to identify if the embedded payroll is enabled. Embedded payroll replaces manual operations processes in GP product with self-service and automated payroll products"
    type: yesno
    sql: ${TABLE}."HAS_EMBEDDED_PAYROLL_ENABLED" ;;
  }

  dimension: legal_entity_name {
    group_label: "Entity Information"
    description: "The name of entity"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: payment_method {
    group_label: "Entity Information"
    description: "Defines whether payroll is paid through Deel or not"
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension_group: created {
    group_label: "Date Fields"
    description: "Creation date of the entity"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: updated {
    group_label: "Date Fields"
    description: "Date when the entity information was last updated"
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: switched_to_deel_payment {
    group_label: "Date Fields"
    description: "Date field to identify when the entity switched their payroll to Deel"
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
    sql: ${TABLE}."SWITCHED_TO_DEEL_PAYMENT_AT" ;;
  }

  measure: count {
    description: "Count of total entities"
    type: count
    drill_fields: [legal_entity_name]
  }
}
