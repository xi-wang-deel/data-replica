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
## Description:'This view reflects a monthly view on the workload of the CSMs, based on factors such as region and segment, as well as number of organizations, types of product and ARR managed; The granularity is Reporting Month & CSM ID';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, granular to reporting month & CSM ID."
  }

  dimension: csm_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.csm_id ;;
    description: "Salesforce identifier for the CSM."
  }

  dimension: csm_name {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Name of the CSM."
  }

  dimension: csm_email {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_email ;;
    description: "Email address of the CSM."
  }

  dimension: csm_region_final {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_region_final ;;
    description: "CSM region, based on the most popular account owner region of their organizations (or their Salesforce region, as a fallback)."
  }

  dimension: csm_sub_region_final {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_sub_region_final ;;
    description: "CSM sub-region, based on the most popular account owner sub-region of their organizations (or their Salesforce sub-region, as a fallback)."
  }

  dimension: csm_manager_name {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_manager_name ;;
    description: "Name of the manager of the CSM."
  }

  dimension: csm_main_segment {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_main_segment ;;
    description: "CSM main segment, based on the most popular segment of their organizations."
  }

  dimension: expected_csm_client_segment {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.expected_csm_client_segment ;;
    description: "Field set from Salesforce, values are the following: SMB L1, MM L3, SMB L2, MM L1, SMB - Pooled Scale, SMB L3, MM L2 or ENT L3."
  }

  dimension: csm_main_segment_adjusted {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_main_segment_adjusted ;;
    description: "CSM main segment adjusted to contain only the level for organizations in North America (e.g. 'l1' instead of 'ent l1')"
  }

  dimension: organization_count {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.organization_count ;;
    description: "Number of organizations managed by the CSM at the reporting date."
    value_format_name: decimal_0
  }

  dimension: organization_count_excluding_outliers {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.organization_count_excluding_outliers ;;
    description: "Number of organizations managed by the CSM at the reporting date, excluding outliers (IQR method based on revenue)."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: csm_product_factor {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.csm_product_factor ;;
    description: "Organization count adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP / USP: 1.25
    * EOR: 1.00
    * IC: 0.75
    * COR: 0.5"
    value_format_name: decimal_0
  }

  dimension: csm_book_size_usd {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.csm_book_size_usd ;;
    description: "ARR in USD of the organizations managed by the CSM."
    value_format_name: usd_0
  }

  dimension: csm_book_size_usd_excluding_outliers {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.csm_book_size_usd_excluding_outliers ;;
    description: "ARR in USD of the organizations managed by the CSM, excluding outliers (IQR method)."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: segment_weight {
    group_label: "Variables"
    type: number
    sql: ${TABLE}.segment_weight ;;
    description: "Organization weight within a CSM's portfolio, based on their maximum number organizations taking into account their segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio)."
    value_format_name: decimal_4
  }

  dimension: ideal_book_size_usd {
    group_label: "Variables"
    type: number
    sql: ${TABLE}.ideal_book_size_usd ;;
    description: "Ideal book size (ARR in USD) for a well-balanced workload based on the CSM's main segment."
    value_format_name: usd_0
  }

  dimension: pushing_book_size_usd {
    group_label: "Variables"
    type: number
    sql: ${TABLE}.pushing_book_size_usd ;;
    description: "Pushing book size (ARR in USD) for a high-intensity workload based on the CSM's main segment."
    value_format_name: usd_0
  }

  dimension: extreme_book_size_usd {
    group_label: "Variables"
    type: number
    sql: ${TABLE}.extreme_book_size_usd ;;
    description: "Extreme book size (ARR in USD) for an extreme-intensity workload based on the CSM's main segment."
    value_format_name: usd_0
  }

  dimension_group: reporting {
    group_label: "Reporting Timeframes"
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_month;;
    description: "Time period for which the information is extracted. "
  }

#}

}
