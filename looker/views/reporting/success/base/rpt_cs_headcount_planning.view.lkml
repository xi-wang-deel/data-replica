view: rpt_cs_headcount_planning {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_success.rpt_cs_headcount_planning
   -- if prod -- analytics.rpt_success.rpt_cs_headcount_planning
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:08/18/25;;
## Updated date:08/18/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, consisting of Reporting Date, CSM Segment Final With PEO and CSM Region Final."
  }

  dimension: csm_segment_final_with_peo {
    group_label: "String Dimensions"
    label: "CSM Segment Final With PEO"
    type: string
    sql: ${TABLE}.csm_segment_final_with_peo ;;
    description: "Same as CSM Segment Final, but breaking out 'PEO' as a separate segment for clients with 10 or more PEO orgs in their BoB."
  }

  dimension: csm_region_final {
    group_label: "String Dimensions"
    label: "CSM Region Final"
    type: string
    sql: ${TABLE}.csm_region_final ;;
    description: "Final CSM Region, equal to the CSM's region in Salesforce (CSM Region)."
  }

  dimension: count_csms_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs"
    type: number
    sql: ${TABLE}.count_csms ;;
    description: "Count of CSMs on the Reporting Date."
    hidden: yes
  }

  dimension: count_csms_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs (excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_excluding_ramping_up ;;
    description: "Count of CSMs on the Reporting Date, excluding those that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs (excl. Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_excluding_long_term_pto ;;
    description: "Count of CSMs on the Reporting Date, excluding those that are in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs (excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs on the Reporting Date, excluding those that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: max_logos_per_csm_ {
    group_label: "Numeric Dimensions"
    label: "Max Logos per CSM"
    type: number
    sql: ${TABLE}.max_logos_per_csm ;;
    description: "Maximum number of organizations per CSM, taking into account their region and CSM segment."
    hidden: yes
  }

  dimension: max_logos_per_csm_80perc_ {
    group_label: "Numeric Dimensions"
    label: "Max Logos per CSM"
    type: number
    sql: ${TABLE}.max_logos_per_csm_80perc ;;
    description: "80% of the maximum number of organizations per CSM, taking into account their region and CSM segment."
    hidden: yes
  }

  dimension: max_logos_total__ {
    group_label: "Numeric Dimensions"
    label: "Max Logos Total"
    type: number
    sql: ${TABLE}.max_logos_total ;;
    description: "Maximum number of organizations for all CSMs, taking into account their region and CSM segment."
    hidden: yes
  }

  dimension: max_logos_total_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Max Logos Total (excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.max_logos_total_excluding_ramping_up ;;
    description: "Maximum number of organizations for all CSMs, taking into account their region and CSM segment, excluding those that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: max_logos_total_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Max Logos Total (excl. Long-Term PTO)"
    type: number
    sql: ${TABLE}.max_logos_total_excluding_long_term_pto ;;
    description: "Maximum number of organizations for all CSMs, taking into account their region and CSM segment, excluding those that are in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: max_logos_total_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Max Logos Total (excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.max_logos_total_excluding_ramping_up_and_long_term_pto ;;
    description: "Maximum number of organizations for all CSMs, taking into account their region and CSM segment, excluding those that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_ramping_up ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count, excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_ramping_up ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count, excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_ramping_up ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count, excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_ramping_up ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count, excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_ramping_up ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count, excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_ramping_up ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count, excl. Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count, excl. Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_product_weight_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count w/ Product Weight)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_product_weight ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (with product weights) in their BoB (Organization Count Product Weight > Max Logos)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_segment_weight_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count w/ Segment Weight)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_segment_weight ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (with segment weights) in their BoB (Organization Count ENT L1 * ENT L1 Weight + Organization Count ENT L2 * ENT L2 Weight + (...) > 1)"
    hidden: yes
  }

  dimension: count_csms_over_capacity_arr_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (ARR)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_arr ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the ARR of their BoB (CSM Book Size USD > Ideal Book Size USD)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_worst_perspective_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Worst Perspective)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_worst_perspective ;;
    description: "Count of CSMs that are considered 'over-capacity' based on their 'worst perspective' workload (highest workload across: Workload based on Organization Count, Workload based on Organization Count with Product Weight, Workload based on Organization Count with Segment Weight, Workload based on ARR)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_scale ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > Max Logos)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_scale_and_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_scale_and_ramping_up ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_scale_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count, excl. Scale & Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_scale_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_scale ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_scale_and_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_scale_and_ramping_up ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_scale_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count, excl. Scale & Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_scale_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity 80% (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count > 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_scale ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_scale_and_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_scale_and_ramping_up ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_scale_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count, excl. Scale & Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_scale_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_scale ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_ramping_up ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count, excl. Scale & Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity 80% (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count between 80% and 100% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_scale ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_scale_and_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_scale_and_ramping_up ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_scale_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count, excl. Scale & Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_scale_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_scale ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of 80% of Max Logos)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_scale_and_ramping_up_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_scale_and_ramping_up ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days)."
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_scale_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count, excl. Scale & Ramping-Up & Long-Term PTO)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_scale_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of 80% of Max Logos), excluding CSMs that are in long-term PTO (30 days or longer)"
    hidden: yes
  }

  dimension: count_csms_under_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity 80% (Org Count, excl. Scale & Ramping-Up)"
    type: number
    sql: ${TABLE}.count_csms_under_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto ;;
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations (excluding the ones in Scale) in their BoB (Organization Count below 80% of 80% of Max Logos), excluding CSMs that are 'ramping-up' (started within the previous 45 days) and/or in long-term PTO (30 days or longer)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_product_weight_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count w/ Product Weight excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_product_weight_excluding_scale ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (with product weights, excluding the ones in Scale) in their BoB (Organization Count Product Weight > Max Logos)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_org_count_segment_weight_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org Count w/ Segment Weight excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_org_count_segment_weight_excluding_scale ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (with segment weights, excluding the ones in Scale) in their BoB (Organization Count ENT L1 * ENT L1 Weight + Organization Count ENT L2 * ENT L2 Weight + (...) > 1)"
    hidden: yes
  }

  dimension: count_csms_over_capacity_arr_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (ARR excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_arr_excluding_scale ;;
    description: "Count of CSMs that are considered 'over-capacity' based on the ARR (excluding organizations in Scale) of their BoB (CSM Book Size USD > Ideal Book Size USD)."
    hidden: yes
  }

  dimension: count_csms_over_capacity_worst_perspective_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Worst Perspective excl. Scale)"
    type: number
    sql: ${TABLE}.count_csms_over_capacity_worst_perspective_excluding_scale ;;
    description: "Count of CSMs that are considered 'over-capacity' based on their 'worst perspective' workload (highest workload across: Workload based on Organization Count Excluding Scale, Workload based on Organization Count with Product Weight Excluding Scale, Workload based on Organization Count with Segment Weight Excluding Scale, Workload based on ARR Excluding Scale)."
    hidden: yes
  }

  dimension: count_organizations_ {
    group_label: "Numeric Dimensions"
    label: "Count Organizations"
    type: number
    sql: ${TABLE}.count_organizations ;;
    description: "Count of organizations on the Reporting Date."
    hidden: yes
  }

  dimension: count_organizations_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (excl. Scale)"
    type: number
    sql: ${TABLE}.count_organizations_excluding_scale ;;
    description: "Count of organizations on the Reporting Date, excluding those belonging to the Scale segment."
    hidden: yes
  }

  dimension: count_organizations_product_weight_ {
    group_label: "Numeric Dimensions"
    label: "Count Organizations w/ Product Weight"
    type: number
    sql: ${TABLE}.count_organizations_product_weight ;;
    description: "Weighted sum of organizations considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    hidden: yes
  }

  dimension: count_organizations_product_weight_excluding_scale_ {
    group_label: "Numeric Dimensions"
    label: "Count Organizations w/ Product Weight (excl. Scale)"
    type: number
    sql: ${TABLE}.count_organizations_product_weight_excluding_scale ;;
    description: "Weighted sum of organizations considering the type of products contracted (considering the product with the highest weight per organization), excluding clients in the Scale segment:
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    hidden: yes
  }

  dimension: is_last_available_reporting_date {
    group_label: "Flags"
    label: "Is Last Available Reporting Date"
    type: yesno
    sql: ${TABLE}.is_last_available_reporting_date ;;
    description: "Flag indicating whether or not the Reporting Date is the last available (to be used as a filter in dashboards)."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Timeframe for which the information is extracted."
  }

#}

}
