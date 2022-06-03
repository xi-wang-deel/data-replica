view: dim_profile {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_PROFILE"
    ;;

  dimension: advance_user_type {
    type: string
    sql: ${TABLE}."ADVANCE_USER_TYPE" ;;
    description: "One-time, repeat, or no advances."
    group_label: "Contractor dimensions"
  }

  dimension: birth_date {
    type: string
    sql: case
          when try_to_date(${TABLE}."BIRTH_DATE", 'DD/MM/YY') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'DD/MM/YY'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'MM/DD/YY') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'MM/DD/YY'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'YY/MM/DD') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'YY/MM/DD'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'YY/DD/MM') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'YY/DD/MM'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'DD/MM/YYYY') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'DD/MM/YYYY'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'MM/DD/YYYY') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'MM/DD/YYYY'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'YYYY/MM/DD') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'YYYY/MM/DD'), 'yyyy-mm-dd')
          when try_to_date(${TABLE}."BIRTH_DATE", 'YYYY/DD/MM') is not null then to_char(try_to_date(${TABLE}."BIRTH_DATE", 'YYYY/DD/MM'), 'yyyy-mm-dd')
          when try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'Mon DD YY') is not null then to_char(try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'Mon DD YY'), 'yyyy-mm-dd')
          when try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'Mon DD YYYY') is not null then to_char(try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'Mon DD YYYY'), 'yyyy-mm-dd')
          when try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'DD Mon YY') is not null then to_char(try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'DD Mon YY'), 'yyyy-mm-dd')
          when try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'DD Mon YYYY') is not null then to_char(try_to_date(replace(${TABLE}."BIRTH_DATE", ','), 'DD Mon YYYY'), 'yyyy-mm-dd')
          when try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon DD YY') is not null then to_char(try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon DD YY'), 'yyyy-mm-dd')
          when try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon DD YYYY') is not null then to_char(try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon DD YYYY'), 'yyyy-mm-dd')
          when try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon-DD-YY') is not null then to_char(try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon-DD-YY'), 'yyyy-mm-dd')
          when try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon-DD-YYYY') is not null then to_char(try_to_date(replace(replace(${TABLE}."BIRTH_DATE", ','), 'Sept', 'September'), 'Mon-DD-YYYY'), 'yyyy-mm-dd')
          else ${TABLE}."BIRTH_DATE"
        end;;
    group_label: "Personal information"
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}."CARD_USER_ID" ;;
    group_label: "Contractor dimensions"
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
    group_label: "Personal information"
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: domain_type {
    type: string
    sql: ${TABLE}."DOMAIN_TYPE" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
    group_label: "Personal information"
  }

  dimension: gender {
    type: string
    sql: null ;;
    group_label: "Personal information"
  }

  dimension_group: got_deel_card {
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
    sql: CAST(${TABLE}."GOT_DEEL_CARD_AT" AS TIMESTAMP_NTZ) ;;
    group_label: "Contractor dimensions"
  }

  dimension: is_churn {
    type: yesno
    sql: ${TABLE}."IS_CHURN" ;;
    group_label: "Client dimensions"
  }

  dimension: is_deel_card_user {
    type: number
    sql: ${TABLE}."IS_DEEL_CARD_USER" ;;
    group_label: "Contractor dimensions"
  }

  dimension: is_employee {
    type: yesno
    sql: ${TABLE}."IS_EMPLOYEE" ;;
  }

  dimension: is_first_profile_with_domain {
    type: yesno
    sql: ${TABLE}."IS_FIRST_PROFILE_WITH_DOMAIN" ;;
    group_label: "Client dimensions"
  }

  dimension: is_opportunity_with_that_domain {
    type: yesno
    sql: ${TABLE}."IS_OPPORTUNITY_WITH_THAT_DOMAIN" ;;
    group_label: "Client dimensions"
  }

  dimension: is_self_signup {
    type: yesno
    sql: ${TABLE}."IS_SELF_SIGNUP" ;;
    group_label: "Client dimensions"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: kyc {
    type: string
    sql: ${TABLE}."KYC" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
    group_label: "Personal information"
  }

  dimension: last_organization_id {
    type: number
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
    group_label: "Client dimensions"
  }

  dimension_group: last_paid_invoice {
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
    sql: ${TABLE}."LAST_PAID_INVOICE" ;;
    group_label: "Client dimensions"
  }

  dimension: last_sf_contact_id {
    type: string
    sql: ${TABLE}."LAST_SF_CONTACT_ID" ;;
    group_label: "Client dimensions"
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension_group: last_login {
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
    sql: ${TABLE}."LAST_LOGIN" ;;
  }

  dimension: org_status {
    type: string
    sql: ${TABLE}."ORG_STATUS" ;;
    group_label: "Client dimensions"
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
    group_label: "Personal information"
  }

  dimension: preferred_withdrawal_currency {
    type: string
    sql: ${TABLE}."PREFERRED_WITHDRAWAL_CURRENCY" ;;
    description: "Default withdrawal currency selected by contractor in the platform"
    group_label: "Contractor dimensions"
  }

  dimension: preferred_withdrawal_method {
    type: string
    sql: ${TABLE}."PREFERRED_WITHDRAWAL_METHOD" ;;
    description: "Default withdrawal method selected by contractor in the platform"
    group_label: "Contractor dimensions"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
    primary_key: yes
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: province_or_state {
    type: string
    map_layer_name: us_states
    sql: ${TABLE}."RESIDENTIAL_PROVINCE" ;;
    group_label: "Personal information"
  }

  dimension: residential_country {
    type: string
    sql: ${TABLE}."RESIDENTIAL_COUNTRY" ;;
    group_label: "Personal information"
  }

  dimension: residential_province {
    type: string
    sql: ${TABLE}."RESIDENTIAL_PROVINCE" ;;
    group_label: "Personal information"
  }

  dimension: residential_province_name {
    type: string
    sql: case
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ON' then 'Ontario'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'QC' then 'Quebec'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NS' then 'Nova Scotia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NB' then 'New Brunswick'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MB' then 'Manitoba'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'BC' then 'British Columbia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'PE' then 'Prince Edward Island'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SK' then 'Saskatchewan'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AB' then 'Alberta'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NL' then 'Newfoundland and Labrador'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AL' then 'Alabama'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AK' then 'Alaska'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AZ' then 'Arizona'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AR' then 'Arkansas'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'CA' then 'California'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'CO' then 'Colorado'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'CT' then 'Connecticut'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'DE' then 'Delaware'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'DC' then 'District of Columbia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'FL' then 'Florida'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'GA' then 'Georgia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'HI' then 'Hawaii'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ID' then 'Idaho'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'IL' then 'Illinois'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'IN' then 'Indiana'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'IA' then 'Iowa'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'KS' then 'Kansas'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'KY' then 'Kentucky'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'LA' then 'Louisiana'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ME' then 'Maine'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MT' then 'Montana'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NE' then 'Nebraska'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NV' then 'Nevada'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NH' then 'New Hampshire'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NJ' then 'New Jersey'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NM' then 'New Mexico'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NY' then 'New York'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NC' then 'North Carolina'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ND' then 'North Dakota'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'OH' then 'Ohio'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'OK' then 'Oklahoma'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'OR' then 'Oregon'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MD' then 'Maryland'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MA' then 'Massachusetts'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MI' then 'Michigan'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MN' then 'Minnesota'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MS' then 'Mississippi'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MO' then 'Missouri'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'PA' then 'Pennsylvania'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'RI' then 'Rhode Island'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SC' then 'South Carolina'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SD' then 'South Dakota'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'TN' then 'Tennessee'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'TX' then 'Texas'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'UT' then 'Utah'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'VT' then 'Vermont'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'VA' then 'Virginia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WA' then 'Washington'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WV' then 'West Virginia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WI' then 'Wisconsin'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WY' then 'Wyoming'
      else ${TABLE}."RESIDENTIAL_PROVINCE"
      end
      ;;
    group_label: "Personal information"
  }

  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
    group_label: "Personal information"
  }

  dimension: team_status {
    type: string
    sql: ${TABLE}."TEAM_STATUS" ;;
    group_label: "Client dimensions"
  }

  dimension: total_advances {
    type: number
    sql: ${TABLE}."TOTAL_ADVANCES" ;;
    group_label: "Contractor dimensions"
  }

  dimension: total_contractor_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTOR_UPLOADED_FILES" ;;
    group_label: "Contractor dimensions"
  }

  dimension: zip {
    type: string
    sql: case
          when ${residential_country} = 'CA' then
            insert(replace(replace(upper(${TABLE}."ZIP"), ' ', ''), 'AB,', ''), 4, 0, ' ')
          else ${TABLE}."ZIP"
        end ;;
    group_label: "Personal information"
  }

  dimension: is_compliance_review_confirmed {
    type: string
    sql: ${TABLE}."IS_COMPLIANCE_REVIEW_CONFIRMED" ;;
    group_label: "Client dimensions"
  }


  ######################
  # CUSTOM DIMENSIONS
  ######################

  dimension: phone_number_no_code {
    type: string
    group_label: "EOR Insurer fields"
    sql: right(${phone_number}, 10) ;;
  }

  dimension: age {
    type: number
    hidden: yes
    sql:
      case
        when try_to_date(${birth_date}) is not null
        and date_trunc('year', ${birth_date}::date) >= '1900-01-01'
        and date_trunc('year', ${birth_date}::date) <= date_trunc('year', current_date::date)
          then date_part('year',current_date) - date_part('year', ${birth_date}::date)
      end;;
  }

  dimension: age_brackets {
    type: string
    sql:
      case
        when ${age} between 16 and 24 then '16 - 24'
        when ${age} between 25 and 34 then '25 - 34'
        when ${age} between 35 and 44 then '35 - 44'
        when ${age} between 45 and 54 then '45 - 54'
        when ${age} between 55 and 64 then '55 - 64'
        when ${age} between 65 and 80 then '65 - 80'
      end;;
    group_label: "Personal information"
  }

  # dd-mm-yyyy for MX providers

  dimension: birth_date_dd_mm_yyyy {
    group_label: "EOR Insurer fields"
    type: string
    sql: concat(split_part(${birth_date}, '-', 3), '-', split_part(${birth_date}, '-', 2), '-', split_part(${birth_date}, '-', 1));;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      profile_id,
      name,
      email,
      legal_company_name
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
  }
}
