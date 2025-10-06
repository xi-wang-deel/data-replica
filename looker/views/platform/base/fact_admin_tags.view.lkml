view: fact_admin_tags {
  sql_table_name:
    -- if dev -- dev_analytics.platform.fact_admin_tags
    -- if prod -- analytics.platform.fact_admin_tags
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: admin_org_link {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID"  ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
    label: "Admin Org Link"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension_group: tag_assigned {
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
    sql: CAST(${TABLE}."TAG_ASSIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: tag_created {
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
    sql: CAST(${TABLE}."TAG_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: tag_description {
    type: string
    sql: ${TABLE}."TAG_DESCRIPTION" ;;
  }

  dimension: tag_id {
    type: number
    sql: ${TABLE}."TAG_ID" ;;
  }

  dimension: tag_name {
    type: string
    sql: ${TABLE}."TAG_NAME" ;;
  }

  dimension: unified_entities{
    type: string
    sql: case
              when contract_id IS NOT NULL then 'contract'
              when organization_id IS NOT NULL then 'organization'
              when profile_id IS NOT NULL then 'profile'
          end;;
  }

  dimension: is_pay_group{
    type: yesno
    description: "identifies organizations with paygroup tags ('paygroup', 'pay group customer')"
    sql: ${TABLE}."IS_PAY_GROUP";;
  }

  dimension: is_tlc_client {
    type: yesno
    description: "Identifies organizations with 'payroll tlc' in their tag name"
    sql: ${TABLE}."TAG_NAME" LIKE '%payroll tlc%' ;;
  }

  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: [id, tag_name]
  }

  measure: distinct_count {
    type: count_distinct
    sql: ${tag_id};;
  }


}
