view: legalpad_salesforce_contacts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales_legalpad.legalpad_salesforce_contacts
    -- if prod -- analytics.dbt_sales_legalpad.legalpad_salesforce_contacts
    ;;

  dimension: accelerator_program {
    type: string
    sql: ${TABLE}."ACCELERATOR_PROGRAM" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: amount_raised {
    type: number
    sql: ${TABLE}."AMOUNT_RAISED" ;;
  }

  dimension: amount_raised_picklist {
    type: string
    sql: ${TABLE}."AMOUNT_RAISED_PICKLIST" ;;
  }

  dimension: approved_eb {
    type: yesno
    sql: ${TABLE}."APPROVED_EB" ;;
  }

  dimension: birth_country {
    type: string
    sql: ${TABLE}."BIRTH_COUNTRY" ;;
  }

  dimension_group: birthdate {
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
    sql: ${TABLE}."BIRTHDATE" ;;
  }

  dimension: booking_status_cp {
    type: string
    sql: ${TABLE}."BOOKING_STATUS_CP" ;;
  }

  dimension: chilipiper_queue {
    type: string
    sql: ${TABLE}."CHILIPIPER_QUEUE" ;;
  }

  dimension: chilipiper_router {
    type: string
    sql: ${TABLE}."CHILIPIPER_ROUTER" ;;
  }

  dimension: citizenship_nationality {
    type: string
    sql: ${TABLE}."CITIZENSHIP_NATIONALITY" ;;
  }

  dimension: contact_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: created_by_id {
    type: string
    sql: ${TABLE}."CREATED_BY_ID" ;;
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
    sql: ${TABLE}."CREATED_DATE" ;;
  }

  dimension: currently_has_visa {
    type: yesno
    sql: ${TABLE}."CURRENTLY_HAS_VISA" ;;
  }

  dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: distro_assigned_cp {
    type: yesno
    sql: ${TABLE}."DISTRO_ASSIGNED_CP" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: eu_resident_gdpr {
    type: yesno
    sql: ${TABLE}."EU_RESIDENT_GDPR" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: has_i_485 {
    type: yesno
    sql: ${TABLE}."HAS_I_485" ;;
  }

  dimension: has_iv_case {
    type: yesno
    sql: ${TABLE}."HAS_IV_CASE" ;;
  }

  dimension: has_opted_out_of_email {
    type: yesno
    sql: ${TABLE}."HAS_OPTED_OUT_OF_EMAIL" ;;
  }

  dimension: how_can_we_help {
    type: string
    sql: ${TABLE}."HOW_CAN_WE_HELP" ;;
  }

  dimension: how_did_you_discover_legalpad {
    type: string
    sql: ${TABLE}."HOW_DID_YOU_DISCOVER_LEGALPAD" ;;
  }

  dimension: i_485_approved {
    type: yesno
    sql: ${TABLE}."I_485_APPROVED" ;;
  }

  dimension: is_email_bounced {
    type: yesno
    sql: ${TABLE}."IS_EMAIL_BOUNCED" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension_group: last_activity {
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
    sql: ${TABLE}."LAST_ACTIVITY_DATE" ;;
  }

  dimension_group: last_distro_route_cp {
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
    sql: ${TABLE}."LAST_DISTRO_ROUTE_CP" ;;
  }

  dimension: last_modified_by_id {
    type: string
    sql: ${TABLE}."LAST_MODIFIED_BY_ID" ;;
  }

  dimension_group: last_modified {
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
    sql: ${TABLE}."LAST_MODIFIED_DATE" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension_group: last_viewed {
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
    sql: ${TABLE}."LAST_VIEWED_DATE" ;;
  }

  dimension: lead_score {
    type: number
    sql: ${TABLE}."LEAD_SCORE" ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: linkedin_profile {
    type: string
    sql: ${TABLE}."LINKEDIN_PROFILE" ;;
  }

  dimension: mailing_city {
    type: string
    sql: ${TABLE}."MAILING_CITY" ;;
  }

  dimension: mailing_country {
    type: string
    sql: ${TABLE}."MAILING_COUNTRY" ;;
  }

  dimension: mailing_state {
    type: string
    sql: ${TABLE}."MAILING_STATE" ;;
  }

  dimension: mailing_street {
    type: string
    sql: ${TABLE}."MAILING_STREET" ;;
  }

  dimension_group: meeting_scheduled {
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
    sql: ${TABLE}."MEETING_SCHEDULED_DATE" ;;
  }

  dimension: meeting_type_cp {
    type: string
    sql: ${TABLE}."MEETING_TYPE_CP" ;;
  }

  dimension_group: most_recent_lp_an_date_iv {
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
    sql: ${TABLE}."MOST_RECENT_LP_AN_DATE_IV" ;;
  }

  dimension_group: most_recent_lp_an_date_niv {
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
    sql: ${TABLE}."MOST_RECENT_LP_AN_DATE_NIV" ;;
  }

  dimension_group: most_recent_lp_an_expiry_date_niv {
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
    sql: ${TABLE}."MOST_RECENT_LP_AN_EXPIRY_DATE_NIV" ;;
  }

  dimension: most_recent_lp_an_type_iv {
    type: string
    sql: ${TABLE}."MOST_RECENT_LP_AN_TYPE_IV" ;;
  }

  dimension: most_recent_lp_an_type_niv {
    type: string
    sql: ${TABLE}."MOST_RECENT_LP_AN_TYPE_NIV" ;;
  }

  dimension_group: most_recent_niv_case_created {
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
    sql: ${TABLE}."MOST_RECENT_NIV_CASE_CREATED" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: no_company_representative {
    type: yesno
    sql: ${TABLE}."NO_COMPANY_REPRESENTATIVE" ;;
  }

  dimension: no_show_cp {
    type: yesno
    sql: ${TABLE}."NO_SHOW_CP" ;;
  }

  dimension: original_source {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE" ;;
  }

  dimension: original_source_drilldown_1 {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE_DRILLDOWN_1" ;;
  }

  dimension: original_source_drilldown_2 {
    type: string
    sql: ${TABLE}."ORIGINAL_SOURCE_DRILLDOWN_2" ;;
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: owns_more_than_50_of_shares {
    type: yesno
    sql: ${TABLE}."OWNS_MORE_THAN_50_OF_SHARES" ;;
  }

  dimension: pending_an_upcoming_event {
    type: yesno
    sql: ${TABLE}."PENDING_AN_UPCOMING_EVENT" ;;
  }

  dimension: phone {
    type: string
    sql: ${TABLE}."PHONE" ;;
  }

  dimension: referral_link {
    type: string
    sql: ${TABLE}."REFERRAL_LINK" ;;
  }

  dimension: referred_by {
    type: string
    sql: ${TABLE}."REFERRED_BY" ;;
  }

  dimension: referrer_s_email {
    type: string
    sql: ${TABLE}."REFERRER_S_EMAIL" ;;
  }

  dimension: sdr_lead_score {
    type: number
    sql: ${TABLE}."SDR_LEAD_SCORE" ;;
  }

  dimension: sdr_owner {
    type: string
    sql: ${TABLE}."SDR_OWNER" ;;
  }

  dimension: sdr_status {
    type: string
    sql: ${TABLE}."SDR_STATUS" ;;
  }

  dimension: self_reported_visa_expiry_date {
    type: string
    sql: ${TABLE}."SELF_REPORTED_VISA_EXPIRY_DATE" ;;
  }

  dimension: spouse_birth_country {
    type: string
    sql: ${TABLE}."SPOUSE_BIRTH_COUNTRY" ;;
  }

  dimension: sql {
    type: yesno
    sql: ${TABLE}."SQL" ;;
  }

  dimension_group: system_modstamp {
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
    sql: ${TABLE}."SYSTEM_MODSTAMP" ;;
  }

  dimension: techstars_program {
    type: string
    sql: ${TABLE}."TECHSTARS_PROGRAM" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: tracking_expiry {
    type: string
    sql: ${TABLE}."TRACKING_EXPIRY" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: venture_backed_founder {
    type: string
    sql: ${TABLE}."VENTURE_BACKED_FOUNDER" ;;
  }

  measure: count {
    type: count
    drill_fields: [name, last_name, first_name]
  }
}
