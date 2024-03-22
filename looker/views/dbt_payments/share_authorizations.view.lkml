view: share_authorizations {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.share_authorizations
        -- if prod -- analytics.dbt_payments.share_authorizations
    ;;

  set: detail {
    fields: [
      share_authorization_id,
      resource_id,
      created_by_profile_id,
      oid,
      resource_type,
      is_revoked
    ]
  }

  dimension: share_authorization_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."SHARE_AUTHORIZATION_ID" ;;
  }

  dimension_group: created {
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

  dimension: created_by_profile_id {
    type: number
    sql: ${TABLE}."CREATED_BY_PROFILE_ID" ;;
  }

  dimension_group: expired {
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
    sql: CAST(${TABLE}."EXPIRED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_revoked {
    type: yesno
    sql: ${TABLE}."IS_REVOKED" ;;
  }

  dimension: oid {
    type: string
    sql: ${TABLE}."OID" ;;
  }

  dimension: resource_id {
    type: number
    sql: ${TABLE}."RESOURCE_ID" ;;
  }

  dimension: resource_type {
    type: string
    sql: ${TABLE}."RESOURCE_TYPE" ;;
  }

  dimension_group: revoked {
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
    sql: CAST(${TABLE}."REVOKED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: updated {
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

  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_creator_profile_id {
    type: count_distinct
    sql: ${created_by_profile_id} ;;
    drill_fields: [detail*]
  }
}
