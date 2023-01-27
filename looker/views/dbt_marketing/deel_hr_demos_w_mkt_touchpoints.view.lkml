view: deel_hr_demos_w_mkt_touchpoints {
  sql_table_name: "DBT_MARKETING"."DEEL_HR_DEMOS_W_MKT_TOUCHPOINTS"
    ;;

    dimension: type {
      type: string
      sql: ${TABLE}."TYPE" ;;
    }

    dimension: event_id {
      type: string
      sql: ${TABLE}."EVENT_ID" ;;
    }

    dimension: who_id {
      type: string
      sql: ${TABLE}."WHO_ID" ;;
    }

    dimension: what_id {
      type: string
      sql: ${TABLE}."WHAT_ID" ;;
    }

    dimension: account_id {
      type: string
      sql: ${TABLE}."ACCOUNT_ID" ;;
    }

    dimension: owner_id {
      type: string
      sql: ${TABLE}."OWNER_ID" ;;
    }

    dimension: subject {
      type: string
      sql: ${TABLE}."SUBJECT" ;;
    }

    dimension_group: created {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."CREATED_DATE" ;;
    }

    dimension_group: activity_time {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."ACTIVITY_DATE_TIME" ;;
    }

    dimension_group: start_time {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."START_DATE_TIME" ;;
    }

    dimension_group: end_time {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."END_DATE_TIME" ;;
    }

    dimension: inbound_product_interest {
      type: string
      sql: ${TABLE}."INBOUND_PRODUCT_INTEREST" ;;
    }

    dimension: meeting_type_cp {
      type: string
      sql: ${TABLE}."MEETING_TYPE_CP" ;;
    }

    dimension: response_status_cp {
      type: string
      sql: ${TABLE}."RESPONSE_STATUS_CP" ;;
    }

    dimension: hubspot_id {
      type: string
      sql: ${TABLE}."HUBSPOT_ID" ;;
    }

    dimension_group: hubspot_email_click_time {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."HUBSPOT_EMAIL_CLICK_TIME" ;;
    }

    dimension: is_attributed {
      type: yesno
      sql: ${TABLE}."IS_ATTRIBUTED" ;;
    }

    dimension_group: attributed {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."ATTRIBUTED_DATE" ;;
    }

    dimension: channel_group_first_touch {
      type: string
      sql: ${TABLE}."CHANNEL_GROUP_FIRST_TOUCH" ;;
    }

    dimension: channel_group_last_touch {
      type: string
      sql: ${TABLE}."CHANNEL_GROUP_LAST_TOUCH" ;;
    }

    dimension: channel_first_touch {
      type: string
      sql: ${TABLE}."CHANNEL_FIRST_TOUCH" ;;
    }

    dimension: channel_last_touch {
      type: string
      sql: ${TABLE}."CHANNEL_LAST_TOUCH" ;;
    }

    dimension: campaign_first_touch {
      type: string
      sql: ${TABLE}."CAMPAIGN_FIRST_TOUCH" ;;
    }

    dimension: campaign_last_touch {
      type: string
      sql: ${TABLE}."CAMPAIGN_LAST_TOUCH" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: count {
      type: count
      drill_fields: []
    }
  }