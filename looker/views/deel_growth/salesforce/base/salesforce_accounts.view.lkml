view: salesforce_accounts {
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_accounts
    -- if prod -- analytics.salesforce.salesforce_accounts
    ;;

  dimension: account_alliance_manager_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ALLIANCE_MANAGER_ID" ;;
  }

  dimension: sdr_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."SDR_OWNER_ID" ;;
  }

  dimension: account_mobility_solutions_consultant_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.account_mobility_solutions_consultant_id ;;
  }

  dimension: csm_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: num_opportunities {
    type: number
    sql: ${TABLE}."NUM_OPPORTUNITIES" ;;
  }

  dimension: account_billing_country_name {
    type: string
    sql: ${TABLE}."ACCOUNT_BILLING_COUNTRY_NAME" ;;
    map_layer_name: countries
  }

  dimension: account_company_size {
    type: string
    sql: ${TABLE}."ACCOUNT_COMPANY_SIZE" ;;
  }

  dimension: account_company_size_segment {
    type: string
    sql: ${TABLE}."ACCOUNT_COMPANY_SIZE_SEGMENT" ;;
  }

  dimension_group: account_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ACCOUNT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: bda_account_status_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}."BDA_ACCOUNT_STATUS_DATE" ;;
  }

  dimension: pre_qualification_completion_score {
    type: string
    sql: ${TABLE}."PRE_QUALIFICATION_COMPLETION_SCORE" ;;
    value_format_name: percent_0
  }

  dimension: account_csm_segment {
    type: string
    sql: ${TABLE}."ACCOUNT_CSM_SEGMENT" ;;
  }

  dimension: account_id {
    group_label: "IDs"
    primary_key: yes
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view"
    }
  }

  dimension: peo_obm_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PEO_OBM_ID" ;;
  }

  dimension: account_industry {
    type: string
    sql: ${TABLE}."ACCOUNT_INDUSTRY" ;;
  }

  dimension: partner_ref_code {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: account_initial_mrr {
    type: number
    sql: ${TABLE}."ACCOUNT_INITIAL_MRR" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ account_id }}/view"
    }
  }

  dimension: account_onboarding_manager_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ONBOARDING_MANAGER_ID" ;;
  }

  dimension: account_owner_id_account_creation {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER_ID_ACCOUNT_CREATION" ;;
  }

  dimension: account_owner_id_current {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER_ID_CURRENT" ;;
  }

  dimension: account_website {
    type: string
    sql: ${TABLE}."ACCOUNT_WEBSITE" ;;
  }

  dimension: crunchbase_latest_round_date {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_latest_round_date ;;
  }

  dimension: crunchbase_url {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_url ;;
  }

  dimension: crunchbase_rank {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_rank ;;
  }

  dimension: crunchbase_categories {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_categories ;;
  }

  dimension: crunchbase_latest_round_funding_type_series {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_latest_round_funding_type_series ;;
  }

  dimension: crunchbase_latest_round_money_raised_in_usd {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_latest_round_money_raised_in_usd ;;
  }

  dimension: crunchbase_country {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_country ;;
  }

  dimension: crunchbase_acquired_by {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_acquired_by ;;
  }

  dimension: crunchbase_number_of_acquisitions {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_number_of_acquisitions ;;
  }

  dimension: crunchbase_all_investors {
    group_label: "Crunchbase"
    type: string
    sql: ${TABLE}.crunchbase_all_investors ;;
  }

  dimension_group: last_activity {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.last_activity_date ;;
    description: "Last Activity Date on this Account. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension: days_since_last_activity {
    type: number
    group_label: "Days Since Last Activity"
    sql:datediff(day, ${last_activity_date}, current_date()) ;;
    description: "Days since the Last Activity on this Account. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension_group: last_activity_gwc_sdr {
    type: time
    timeframes: [date, week, month, quarter, year]
    label: "Last GWC SDR Activity"
    sql: ${TABLE}.last_activity_date_gwc_sdr ;;
    description: "Last Activity Date on this Account where the Activity Owner is a GWC SDR. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension: days_since_last_activity_gwc_sdr {
    type: number
    group_label: "Days Since Last Activity"
    label: "Days Since Last GWC SDR Activity"
    sql:datediff(day, ${last_activity_gwc_sdr_date}, current_date()) ;;
    description: "Days since the Last Activity on this Account  where the Activity Owner is a GWC SDR. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension_group: last_activity_ae {
    type: time
    timeframes: [date, week, month, quarter, year]
    label: "Last AE Activity"
    sql: ${TABLE}.last_activity_date_ae ;;
    description: "Last Activity Date on this Account where the Activity Owner is an AE. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension: days_since_last_activity_ae {
    type: number
    group_label: "Days Since Last Activity"
    label: "Days Since Last AE Activity"
    sql:datediff(day, ${last_activity_ae_date}, current_date()) ;;
    description: "Days since the Last Activity on this Account where the Activity Owner is an AE. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension_group: last_activity_gwc {
    type: time
    timeframes: [date, week, month, quarter, year]
    label: "Last GWC Activity"
    sql: ${TABLE}.last_activity_date_gwc ;;
    description: "Last Activity Date on this Account where the Activity Owner is a GWC. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension: days_since_last_activity_gwc {
    type: number
    group_label: "Days Since Last Activity"
    label: "Days Since Last GWC Activity"
    sql:datediff(day, ${last_activity_gwc_date}, current_date()) ;;
    description: "Days since the Last Activity on this Account where the Activity Owner is a GWC. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension_group: last_activity_sdr {
    type: time
    timeframes: [date, week, month, quarter, year]
    label: "Last SDR Activity"
    sql: ${TABLE}.last_activity_date_sdr ;;
    description: "Last Activity Date on this Account where the Activity Owner is a SDR. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension: days_since_last_activity_sdr {
    type: number
    group_label: "Days Since Last Activity"
    label: "Days Since Last SDR Activity"
    sql:datediff(day, ${last_activity_sdr_date}, current_date()) ;;
    description: "Days since the Last Activity on this Account where the Activity Owner is a SDR. Valid activities must have an Activity Type that is not 'Other'."
  }

  dimension: current_eor_provider {
    type: string
    sql: ${TABLE}."CURRENT_CONTRACTOR_EOR_PROVIDER" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: bda_account_status {
    type: string
    sql: ${TABLE}."BDA_ACCOUNT_STATUS" ;;
  }

  dimension: account_status {
    type: string
    sql: ${TABLE}."ACCOUNT_STATUS" ;;
  }

  dimension: account_source {
    type: string
    sql: ${TABLE}."ACCOUNT_SOURCE" ;;
  }

  dimension: is_reseller {
    type: yesno
    sql: ${TABLE}."IS_RESELLER" ;;
  }

  dimension: is_opted_out_of_client_testimonial {
    type: yesno
    sql: ${TABLE}.is_opted_out_of_client_testimonial ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: partner_priority {
    type: string
    sql: ${TABLE}."PARTNER_PRIORITY" ;;
  }

  dimension: partner_type {
    type: string
    sql: ${TABLE}."PARTNER_TYPE" ;;
  }

  dimension: partner_channel {
    description: "Field dedicated to the channel source of this partnership and can be Services, Venture or Product"
    type: string
    sql: ${TABLE}."PARTNER_CHANNEL" ;;
  }

  dimension: record_type_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."RECORD_TYPE_ID" ;;
  }

  dimension: bdr_account_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."BDR_ACCOUNT_OWNER_ID" ;;
  }

  dimension: num_contacts {
    description: "Number of contacts associated with the account"
    type: number
    sql: ${TABLE}."NUM_CONTACTS" ;;
  }

  measure: num_accounts {
    type: count_distinct
    label: "# Accounts"
    sql: ${account_id} ;;
    drill_fields: [account_name, account_status, account_id, account_created_date]
  }

  dimension: total_workforce_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce"
    sql: ${TABLE}.total_workforce ;;
  }

  dimension: total_workforce_nam_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - NAM"
    sql: ${TABLE}.total_workforce_nam ;;
  }

  dimension: total_workforce_emea_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - EMEA"
    sql: ${TABLE}.total_workforce_emea ;;
  }

  dimension: total_workforce_latam_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - LATAM"
    sql: ${TABLE}.total_workforce_latam ;;
  }

  dimension: total_workforce_apac_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - APAC"
    sql: ${TABLE}.total_workforce_apac ;;
  }

  dimension: is_demandbase_paid_abm_account {
    group_label: "Demandbase Fields"
    description: "Boolean (Yes / No) to identify Salesforce Account IDs, which are being targeted by paid marketing using Demandbase."
    type: yesno
    sql:  ${TABLE}."IS_DEMANDBASE_PAID_ABM_ACCOUNT";;
  }

  dimension: demandbase_journey_stage_status {
    group_label: "Demandbase Fields"
    label: "Demandbase: Journey Stage of Account"
    type: string
    sql: ${TABLE}."DEMANDBASE_JOURNEY_STAGE_STATUS" ;;
  }

  dimension: demandbase_qualification_score_label {
    group_label: "Demandbase Fields"
    label: "Demandbase: Qualification Score Label"
    description: "Grouping of 'Demandbase: Qualification Score'. 0 - 50: Unlikely, 50-90: Likely, +90: Very Likely"
    type: string
    sql: case when ${TABLE}."DEMANDBASE_QUALIFICATION_SCORE" >= 90 then 'Very Likely'
          when ${TABLE}."DEMANDBASE_QUALIFICATION_SCORE" between 50 and 89 then 'Likely'
            when ${TABLE}."DEMANDBASE_QUALIFICATION_SCORE" < 50 then 'Unlikely'
         end;;
  }

  dimension: demandbase_pipeline_prediction_score_label {
    group_label: "Demandbase Fields"
    label: "Demandbase: Pipeline Prediction Score Label"
    description: "Grouping of 'Demandbase: Pipeline Prediction Score'. 0 - 50: Unlikely, 50-90: Likely, +90: Very Likely"
    type: string
    sql: case when ${TABLE}."DEMANDBASE_PIPELINE_PREDICTION_SCORE" >= 90 then 'Very Likely'
          when ${TABLE}."DEMANDBASE_PIPELINE_PREDICTION_SCORE" between 50 and 89 then 'Likely'
            when ${TABLE}."DEMANDBASE_PIPELINE_PREDICTION_SCORE" < 50 then 'Unlikely'
         end;;
  }

  dimension: parent_account_id {
    group_label: "IDs"
    label: "Parent Account Salesforce ID"
    description: "Parent account Id in the salesforce hierarchy"
    type: string
    sql: ${TABLE}."PARENT_ACCOUNT_ID" ;;
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view"
    }
  }

  dimension: potential_ics_discovery_notes {
    label: "Potential ICs:  Discovery Notes"
    description: "Notes for the potential ICs field"
    type: string
    sql: ${TABLE}."POTENTIAL_ICS_DISCOVERY_NOTES" ;;
  }

  dimension: ae_territory_designation {
    label: "Territory Designation"
    description: "Classifies the Sales Rep territory as Primary or Secondary"
    type: string
    sql: ${TABLE}."AE_TERRITORY_DESIGNATION" ;;
  }

  dimension: deel_it_solutions_consultant_id {
    label: "Deel IT Solution Consultant ID"
    description: "Salesforce user id for the Deel IT Solution Consultant of the Account"
    type: string
    sql: ${TABLE}."DEEL_IT_SOLUTIONS_CONSULTANT_ID" ;;
  }

  dimension: hris_solutions_consultant_id {
    label: "HRIS Solution Consultant ID"
    description: "Salesforce user id for the HRIS Solution Consultant of the Account"
    type: string
    sql: ${TABLE}.hris_solutions_consultant_id ;;
  }

  dimension: account_tags {
    label: "Salesforce Account Tags"
    description: "Account tags from salesforce"
    type: string
    sql: ${TABLE}.account_tags ;;
  }

  measure: demandbase_pipeline_prediction_score {
    group_label: "Demandbase Measures"
    description: "Demandbase: Qualification score based on likelihood of account becoming an opportunity in next 30 days."
    type: average
    sql: ${TABLE}."DEMANDBASE_PIPELINE_PREDICTION_SCORE";;
    value_format_name: decimal_1
  }

  measure: demandbase_qualification_score {
    group_label: "Demandbase Measures"
    description: "Demandbase: Qualification score based on likelihood of account ever becoming a customer"
    type: average
    sql: ${TABLE}."DEMANDBASE_QUALIFICATION_SCORE";;
    value_format_name: decimal_1
  }

  measure: total_workforce {
    type: sum
    label: "# Total Workforce"
    sql: ${TABLE}.total_workforce ;;
    drill_fields: [account_name, account_status, account_id, account_created_date]
  }

  measure: total_workforce_nam {
    type: sum
    label: "# Total Workforce - NAM"
    sql: ${TABLE}.total_workforce_nam ;;
    drill_fields: [account_name, account_status, account_id, account_created_date]
  }

  measure: total_workforce_emea {
    type: sum
    label: "# Total Workforce - EMEA"
    sql: ${TABLE}.total_workforce_emea ;;
    drill_fields: [account_name, account_status, account_id, account_created_date]
  }

  measure: total_workforce_latam {
    type: sum
    label: "# Total Workforce - LATAM"
    sql: ${TABLE}.total_workforce_latam ;;
    drill_fields: [account_name, account_status, account_id, account_created_date]
  }

  measure: total_workforce_apac {
    type: sum
    label: "# Total Workforce - APAC"
    sql: ${TABLE}.total_workforce_apac ;;

  }

  measure: potential_ics {
    type: sum
    label: "# Potential ICs"
    sql: ${TABLE}.potential_ics ;;
    value_format_name: decimal_0

  }

  set: accounts_dimensions {
    fields: [
      account_id,
      account_owner_id_current,
      account_billing_country_name,
      account_company_size,
      account_company_size_segment,
      account_created_raw,
      account_created_date,
      account_created_week,
      account_created_month,
      account_created_quarter,
      account_created_year,
      account_csm_segment,
      account_industry,
      account_name,
      account_status,
      account_type,
      is_demandbase_paid_abm_account,
      demandbase_journey_stage_status,
      demandbase_pipeline_prediction_score_label,
      demandbase_qualification_score_label,
      potential_ics_discovery_notes,
      potential_ics,
      parent_account_id,
      bda_account_status_date_date
    ]
  }
}
