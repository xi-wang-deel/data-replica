view: salesforce_campaigns {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.salesforce_campaigns
    -- if prod -- analytics.dbt_marketing.salesforce_campaigns
    ;;

    dimension: campaign_name {
      type: string
      sql: ${TABLE}."CAMPAIGN_NAME" ;;
    }

    dimension: campaign_id {
      type: string
      sql: ${TABLE}."CAMPAIGN_ID" ;;
    }

    dimension: is_paid_campaign {
      type: yesno
      sql: ${TABLE}."IS_PAID_CAMPAIGN" ;;
    }

    dimension_group: campaign_created_date {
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
      sql: ${TABLE}."CAMPAIGN_CREATED_DATE" ;;
    }

    dimension: campaign_member_id {
      type: string
      sql: ${TABLE}."CAMPAIGN_MEMBER_ID" ;;
    }

    dimension: lead_id {
      type: string
      sql: ${TABLE}."LEAD_ID" ;;
    }

    dimension: contact_id {
      type: string
      sql: ${TABLE}."CONTACT_ID" ;;
    }

    dimension: name {
      type: string
      sql: ${TABLE}."NAME" ;;
    }

    dimension: title {
      type: string
      sql: ${TABLE}."TITLE" ;;
    }

    dimension: country {
      type: string
      sql: ${TABLE}."COUNTRY" ;;
    }

    dimension: city {
      type: string
      sql: ${TABLE}."CITY" ;;
    }

    dimension: email {
      type: string
      sql: ${TABLE}."EMAIL" ;;
    }

    dimension: phone {
      type: string
      sql: ${TABLE}."PHONE" ;;
    }

    dimension: mobile_phone {
      type: string
      sql: ${TABLE}."MOBILE_PHONE" ;;
    }

    dimension: do_not_call {
      type: yesno
      sql: ${TABLE}."DO_NOT_CALL" ;;
    }

    dimension: lead_source {
      type: string
      sql: ${TABLE}."LEAD_SOURCE" ;;
    }

    dimension: company_or_account {
      type: string
      sql: ${TABLE}."COMPANY_OR_ACCOUNT" ;;
    }

    dimension: recipient_type {
      type: string
      sql: ${TABLE}."RECIPIENT_TYPE" ;;
    }

    dimension: campaign_type {
      type: string
      sql: ${TABLE}."CAMPAIGN_TYPE" ;;
    }

    dimension: hubspot_id {
      type: string
      sql: ${TABLE}."HUBSPOT_ID" ;;
    }

    dimension_group: object_created_date {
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
      sql: ${TABLE}."object_created_DATE" ;;
    }

    dimension_group: first_demo_date {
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
      sql: ${TABLE}."FIRST_DEMO_DATE" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: sent {
      type: sum
      sql: ${TABLE}."SENT" ;;
      drill_fields: []
    }

    measure: object_created {
      type: sum
      sql: ${TABLE}."OBJECT_CREATED" ;;
      drill_fields: []
    }

    measure: demo_booked {
      type: sum
      sql: ${TABLE}."DEMO_BOOKED" ;;
      drill_fields: []
    }

    measure: demo_completed {
      type: sum
      sql: ${TABLE}."DEMO_COMPLETED" ;;
      drill_fields: []
    }

    measure: converted_to_opp {
      type: sum
      sql: ${TABLE}."CONVERTED_TO_OPP" ;;
      drill_fields: []
    }

    measure: opp_closed_won {
      type: sum
      sql: ${TABLE}."OPP_CLOSED_WON" ;;
      drill_fields: []
    }
  }
