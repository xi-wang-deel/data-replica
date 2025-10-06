view: cs_workforce_management {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.cs_workforce_management
   -- if prod -- analytics.customer_success.cs_workforce_management
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:02/04/25;;
## Updated date:02/04/25;;
## Description:'This view reflects a monthly view on the workload of the CSMs, based on factors such as region and segment, as well as number of organizations, types of product and ARR managed; The granularity is Reporting Date & CSM ID';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    group_label: "Identifiers"
    label: "Unique Key"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, granular to Reporting Date & CSM ID."
  }

  dimension: csm_id {
    group_label: "Identifiers"
    label: "CSM ID"
    type: string
    sql: ${TABLE}.csm_id ;;
    description: "Salesforce identifier for the CSM."
  }

  dimension: csm_name {
    group_label: "String Dimensions"
    label: "CSM Name"
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Name of the CSM."
  }

  dimension: csm_email {
    group_label: "String Dimensions"
    label: "CSM Email"
    type: string
    sql: ${TABLE}.csm_email ;;
    description: "Email address of the CSM."
  }

  dimension: csm_region {
    group_label: "String Dimensions"
    label: "CSM Region"
    type: string
    sql: ${TABLE}.csm_region ;;
    description: "Region of the organization's CSM."
  }

  dimension: csm_sub_region {
    group_label: "String Dimensions"
    label: "CSM Sub-Region"
    type: string
    sql: ${TABLE}.csm_sub_region ;;
    description: "Sub-Region of the organization's CSM."
  }

  dimension: csm_bob_region {
    group_label: "String Dimensions"
    label: "CSM BoB Region"
    type: string
    sql: ${TABLE}.csm_bob_region ;;
    description: "CSM 'book-of-business' Region, based on the most popular Account Owner Region among their organizations."
  }

  dimension: csm_bob_sub_region {
    group_label: "String Dimensions"
    label: "CSM BoB Sub-Region"
    type: string
    sql: ${TABLE}.csm_bob_sub_region ;;
    description: "CSM 'book-of-business' Sub-Region, based on the most popular Account Owner Sub-Region among their organizations."
  }

  dimension: csm_region_final {
    group_label: "String Dimensions"
    label: "CSM Region Final"
    type: string
    sql: ${TABLE}.csm_region_final ;;
    description: "Final CSM Region, equal to the CSM's region in Salesforce (CSM Region)."
  }

  dimension: csm_sub_region_final {
    group_label: "String Dimensions"
    label: "CSM Sub-Region Final"
    type: string
    sql: ${TABLE}.csm_sub_region_final ;;
    description: "Final CSM Sub-Region, equal to the CSM's region in Salesforce (CSM Region)."
  }

  dimension: csm_manager_name {
    group_label: "String Dimensions"
    label: "CSM Manager Name"
    type: string
    sql: ${TABLE}.csm_manager_name ;;
    description: "Name of the manager of the CSM."
  }

  dimension: csm_job_title_adjusted {
    group_label: "String Dimensions"
    label: "CSM Job Title Adjusted"
    type: string
    sql: ${TABLE}.csm_job_title_adjusted ;;
    description: "The simplified job title of the CSM assigned to that Account in the Reporting Date."
  }

  dimension: csm_job_title_client_revenue_segment {
    group_label: "String Dimensions"
    label: "CSM Job Title Client Revenue Segment"
    type: string
    sql: ${TABLE}.csm_job_title_client_revenue_segment ;;
    description: "CSM's client revenue segment, based on their job title:
    * Associate CSM: L3
    * CSM: L2
    * Senior CSM: L1"
  }

  dimension: csm_bob_client_ts_segment {
    group_label: "String Dimensions"
    label: "CSM BoB Client Team-Size Segment"
    type: string
    sql: ${TABLE}.csm_bob_client_ts_segment ;;
    description: "CSM's client team-size segment, based on the most popular team-size among their book-of-business (ENT / MM / SMB)."
  }

  dimension: csm_segment_final {
    group_label: "String Dimensions"
    label: "CSM Segment Final"
    type: string
    sql: ${TABLE}.csm_segment_final ;;
    description: "CSM's client CSM segment, a combination of CSM BoB Client TS Segment and CSM Job Title Client Revenue Segment."
  }

  dimension: csm_segment_final_with_peo {
    group_label: "String Dimensions"
    label: "CSM Segment Final (with PEO)"
    type: string
    sql: ${TABLE}.csm_segment_final_with_peo ;;
    description: "Same as CSM Segment Final, but breaking out 'PEO' as a separate segment for clients with 10 or more PEO orgs in their BoB."
  }

  dimension: count_organizations_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations ;;
    description: "Number of organizations managed by the CSM at the reporting date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_excluding_scale ;;
    description: "Number of organizations managed by the CSM at the reporting date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_product_weight_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_product_weight ;;
    description: "Weighted sum of organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_product_weight_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_product_weight_excluding_scale ;;
    description: "Weighted sum of organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization), excluding clients in the Scale segment:
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_entl1_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_entl1 ;;
    description: "Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_entl2_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_entl2 ;;
    description: "Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_entl3_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_entl3 ;;
    description: "Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_mml1_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_mml1 ;;
    description: "Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_mml2_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_mml2 ;;
    description: "Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_mml3_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_mml3 ;;
    description: "Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_smbl1_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_smbl1 ;;
    description: "Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_smbl2_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_smbl2 ;;
    description: "Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_smbl3_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_smbl3 ;;
    description: "Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Date."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_entl1_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_entl1_excluding_scale ;;
    description: "Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_entl2_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_entl2_excluding_scale ;;
    description: "Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_entl3_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_entl3_excluding_scale ;;
    description: "Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_mml1_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_mml1_excluding_scale ;;
    description: "Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_mml2_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_mml2_excluding_scale ;;
    description: "Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_mml3_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_mml3_excluding_scale ;;
    description: "Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_smbl1_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_smbl1_excluding_scale ;;
    description: "Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_smbl2_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_smbl2_excluding_scale ;;
    description: "Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: count_organizations_smbl3_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.count_organizations_smbl3_excluding_scale ;;
    description: "Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: csm_book_size_usd_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.csm_book_size_usd ;;
    description: "ARR in USD of the organizations managed by the CSM in the last complete month."
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
    hidden: yes
  }

  dimension: csm_book_size_usd_excluding_scale_ {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.csm_book_size_usd_excluding_scale ;;
    description: "ARR in USD of the organizations managed by the CSM in the last complete month, excluding clients in the Scale segment."
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
    hidden: yes
  }

  dimension: max_logos_ {
    group_label: "Variables"
    label: "Max Logos"
    type: number
    sql: ${TABLE}.max_logos ;;
    description: "Maximum number of organizations per CSM, taking into account their region and CSM segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: max_logos_80perc_ {
    group_label: "Variables"
    label: "Max Logos 80%"
    type: number
    sql: ${TABLE}.max_logos_80perc ;;
    description: "80% of the maximum number of organizations per CSM, taking into account their region and CSM segment."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: segment_weight_ {
    group_label: "Variables"
    label: "Segment Weight"
    type: number
    sql: ${TABLE}.segment_weight ;;
    description: "Organization weight within a CSM's portfolio, based on their maximum number of organizations, taking into account their region and CSM segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio)."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: segment_weight_80perc_ {
    group_label: "Variables"
    label: "Segment Weight 80%"
    type: number
    sql: ${TABLE}.segment_weight_80perc ;;
    description: "Organization weight within a CSM's portfolio, based on 80% of their maximum number of organizations, taking into account their region and CSM segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio)."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: ideal_book_size_usd {
    group_label: "Variables"
    label: "Ideal Book Size USD"
    type: number
    sql: ${TABLE}.ideal_book_size_usd ;;
    description: "Ideal book size (ARR in USD) for a well-balanced workload based on the CSM's region and CSM segment."
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
  }

  dimension: entl1_weight_ {
    group_label: "Variables"
    label: "ENT L1 Weight"
    type: number
    sql: ${TABLE}.entl1_weight ;;
    description: "BoB weight of an organization in the 'ENT L1' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: entl1_weight_80perc_ {
    group_label: "Variables"
    label: "ENT L1 Weight 80%"
    type: number
    sql: ${TABLE}.entl1_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'ENT L1' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: entl2_weight_ {
    group_label: "Variables"
    label: "ENT L2 Weight"
    type: number
    sql: ${TABLE}.entl2_weight ;;
    description: "BoB weight of an organization in the 'ENT L2' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: entl2_weight_80perc_ {
    group_label: "Variables"
    label: "ENT L2 Weight 80%"
    type: number
    sql: ${TABLE}.entl2_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'ENT L2' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: entl3_weight_ {
    group_label: "Variables"
    label: "ENT L3 Weight"
    type: number
    sql: ${TABLE}.entl3_weight ;;
    description: "BoB weight of an organization in the 'ENT L3' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: entl3_weight_80perc_ {
    group_label: "Variables"
    label: "ENT L3 Weight 80%"
    type: number
    sql: ${TABLE}.entl3_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'ENT L3' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: mml1_weight_ {
    group_label: "Variables"
    label: "MM L1 Weight"
    type: number
    sql: ${TABLE}.mml1_weight ;;
    description: "BoB weight of an organization in the 'MM L1' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: mml1_weight_80perc_ {
    group_label: "Variables"
    label: "MM L1 Weight 80%"
    type: number
    sql: ${TABLE}.mml1_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'MM L1' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: mml2_weight_ {
    group_label: "Variables"
    label: "MM L2 Weight"
    type: number
    sql: ${TABLE}.mml2_weight ;;
    description: "BoB weight of an organization in the 'MM L2' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: mml2_weight_80perc_ {
    group_label: "Variables"
    label: "MM L2 Weight 80%"
    type: number
    sql: ${TABLE}.mml2_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'MM L2' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: mml3_weight_ {
    group_label: "Variables"
    label: "MM L3 Weight"
    type: number
    sql: ${TABLE}.mml3_weight ;;
    description: "BoB weight of an organization in the 'MM L3' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: mml3_weight_80perc_ {
    group_label: "Variables"
    label: "MM L3 Weight 80%"
    type: number
    sql: ${TABLE}.mml3_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'MM L3' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: smbl1_weight_ {
    group_label: "Variables"
    label: "SMB L1 Weight"
    type: number
    sql: ${TABLE}.smbl1_weight ;;
    description: "BoB weight of an organization in the 'SMB L1' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: smbl1_weight_80perc_ {
    group_label: "Variables"
    label: "SMB L1 Weight 80%"
    type: number
    sql: ${TABLE}.smbl1_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'SMB L1' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: smbl2_weight_ {
    group_label: "Variables"
    label: "SMB L2 Weight"
    type: number
    sql: ${TABLE}.smbl2_weight ;;
    description: "BoB weight of an organization in the 'SMB L2' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: smbl2_weight_80perc_ {
    group_label: "Variables"
    label: "SMB L2 Weight 80%"
    type: number
    sql: ${TABLE}.smbl2_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'SMB L2' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: smbl3_weight_ {
    group_label: "Variables"
    label: "SMB L3 Weight"
    type: number
    sql: ${TABLE}.smbl3_weight ;;
    description: "BoB weight of an organization in the 'SMB L3' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: smbl3_weight_80perc_ {
    group_label: "Variables"
    label: "SMB L3 Weight 80%"
    type: number
    sql: ${TABLE}.smbl3_weight_80perc ;;
    description: "BoB weight (80% capacity) of an organization in the 'SMB L3' segment - to be used for pivoting in Looker."
    value_format_name: decimal_3
    hidden: yes
  }

  dimension: is_csm_ramping_up {
    group_label: "Booleans"
    label: "Is CSM Ramping Up"
    type: yesno
    sql: ${TABLE}.is_csm_ramping_up ;;
    description: "Flag indicating whether or not the CSM has started their employment within the previous 45 days."
  }

  dimension: is_peo_csm {
    group_label: "Booleans"
    label: "Is PEO CSM"
    type: yesno
    sql: ${TABLE}.is_peo_csm ;;
    description: "Flag indicating whether or not the CSM is a PEO CSM (has 10 or more PEO organizations, or was appointed as such by CS Leadership)."
  }

  dimension: is_csm_segment_overridden {
    group_label: "Booleans"
    label: "Is CSM Segment Overridden"
    type: yesno
    sql: ${TABLE}.is_csm_segment_overridden ;;
    description: "Flag indicating whether or not the CSM's segment has been manually overriden."
  }

  dimension: is_last_available_reporting_date {
    group_label: "Booleans"
    label: "Is Last Available Reporting Date"
    type: yesno
    sql: ${TABLE}.is_last_available_reporting_date ;;
    description: "Flag indicating whether or not the Reporting Date is the last available (to be used as a filter in dashboards)."
  }

  dimension: is_last_available_reporting_date_of_month {
    group_label: "Booleans"
    label: "Is Last Available Reporting Date (Of Month)"
    type: yesno
    sql: ${TABLE}.is_last_available_reporting_date_of_month ;;
    description: "Flag indicating whether or not or not the Reporting Date is the latest available in the model for that month - should correspond to the last day of the month for past months and to the day before for the current month."
  }

  dimension: is_long_term_pto {
    group_label: "Booleans"
    label: "Is Long-Term PTO"
    type: yesno
    sql: ${TABLE}.is_long_term_pto ;;
    description: "Flag indicating whether or not the CSM is in long-term PTO (30 days or longer) as of the reporting date."
  }

  dimension: minutes_called {
    type: number
    sql: ${TABLE}.total_minutes_called ;;
    hidden: yes
  }

  dimension: calls {
    type: number
    sql: ${TABLE}.total_calls ;;
    hidden: yes
  }

  dimension_group: reporting {
    group_label: "Reporting Timeframes"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date;;
    description: "Time period for which the information is extracted. "
  }

#}

}
