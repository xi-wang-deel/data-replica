 include: "../base/slack_deel__centralized_payroll_reporting_.view.lkml"

  view: +slack_deel__centralized_payroll_reporting_ {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/24;;
## Updated date:12/14/24;;
## Description:'Extends Base View'


##################
#------SETS------#
##################

#{

    set: detail {
      fields: [submission_id, submission_week_week, reporting_created_at_date, country_name,
        assigned_prm_emails, assigned_regional_leads_list, assigned_team_leads_list,
        is_reporting_submission_late, is_any_delta_above_threshold, total_cases_delta_above_threshold
      ]
    }

    set: base_detail {
      fields: [submission_id, submission_week_week, reporting_created_at_date, country_name,
        assigned_prm_emails, assigned_regional_leads_list, assigned_team_leads_list
      ]
    }

#}

##################
#---PARAMETERS---#
##################

#{


 parameter: timeframe_picker {
   label: "Timeframe Aggregation"
   type: string
   allowed_value: { value: "Date" }
   allowed_value: { value: "Week" }
   allowed_value: { value: "Month" }
   allowed_value: { value: "Quarter" }
   default_value: "Date"
   description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
 }

 dimension: dynamic_timeframe_created {
   label: "Created Dynamic Timeframe"
   group_label: "0 - Created At Timeframes"
   type: string
   sql:
       CASE
       WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${reporting_created_at_date})
       WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${reporting_created_at_week})
       WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${reporting_created_at_month})
       WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${reporting_created_at_quarter})
       END ;;
   description: "Dynamic field that allows diverse timeframes agregation for the field Created_At. Insert the Timeframe Aggregation Filter to make it work"
 }

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{



#}

##################
#----MEASURES----#
##################

#{

    measure: count {
      type: count
      drill_fields: [detail*]
      link: {label: "Sorted list"  url: "{{ sorted_submissions._link }}&sorts=slack_deel__centralized_payroll_reporting.submission_id+asc"}
    }

    measure: sorted_submissions {
      drill_fields: [detail*]
      hidden:yes
      sql: 1=1 ;;
    }

    measure: count_cases_with_any_diff {
      label: "# Cases w/Any KPI diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_any_delta_above_threshold: "Yes"]
      drill_fields: [detail*]
    }

    measure: count_cases_with_late_submission{
      label: "# Cases w/Late Submission"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_reporting_submission_late: "Yes"]
      drill_fields: [detail*]
    }

  ############ZD############

    measure: count_cases_with_zd_solved_diff {
      label: "# Cases w/ZD Solved diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_zd_solved_tickets_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, zd_total_tickets_resolved, tickets_total_solved, zd_solved_tickets_delta, is_zd_solved_tickets_delta_above_threshold ]
    }

    measure: count_cases_with_zd_frt_diff {
      label: "# Cases w/ZD FRT diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_zd_frt_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, zd_frt_pct, tickets_pct_first_reply_time_sla_tickets_adherence, zd_frt_delta, is_zd_frt_delta_above_threshold ]
    }

    measure: count_cases_with_zd_nrt_diff {
      label: "# Cases w/ZD NRT diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_zd_nrt_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, zd_nrt_pct, tickets_pct_next_reply_time_sla_instances_adherence, zd_nrt_delta, is_zd_nrt_delta_above_threshold ]
    }

    measure: count_cases_with_zd_tpt_diff {
      label: "# Cases w/ZD TPT diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_zd_tpt_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, zd_tpt_solved_within_24hs_pct, pct_requester_wait_time_sla_tpt_tickets_adherence, zd_tpt_delta, is_zd_tpt_delta_above_threshold ]
    }

    measure: count_cases_with_zd_csat_diff {
      label: "# Cases w/ZD CSAT diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_zd_csat_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, zd_tickets_with_csat_higher_than_4_pct, pct_csat_score_positive, zd_csat_delta, is_zd_csat_delta_above_threshold ]
    }

  ############JIRA############

    measure: count_cases_with_jira_risks_diff {
      label: "# Cases w/JIRA Risks diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_jira_risks_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, total_number_of_risk_events, total_jira_risks, jira_risks_delta, is_jira_risks_delta_above_threshold ]
    }

  ############ODP############

    measure: count_cases_with_odp_eor_diff {
      label: "# Cases w/EOR Active diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_odp_eor_cycles_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, odp_total_number_of_eor, total_eor_payroll_cycles, odp_eor_cycles_delta, is_odp_eor_cycles_delta_above_threshold ]
    }

    measure: count_cases_with_odp_gp_diff {
      label: "# Cases w/GP Active diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_odp_gp_cycles_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, odp_total_number_of_gp, total_gp_payroll_cycles, odp_gp_cycles_delta, is_odp_gp_cycles_delta_above_threshold ]
    }

    measure: count_cases_with_eor_handled_per_prm_diff {
      label: "# Cases w/EOR Handled x PRM diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [is_eor_ees_by_prm_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, total_number_of_eor_ees_handled_per_prm, eor_ees_per_prm, eor_ees_by_prm_delta, is_eor_ees_by_prm_delta_above_threshold ]
    }

    measure: count_cases_with_gp_handled_per_prm_diff {
      label: "# Cases w/GP Handled x PRM diff"
      group_label: "3 - Controls Delta"
      type: count
      filters: [ is_gp_ees_by_prm_delta_above_threshold: "Yes"]
      drill_fields: [base_detail*, total_number_of_gp_ees_handled_per_prm, gp_ees_per_prm, gp_ees_by_prm_delta, is_gp_ees_by_prm_delta_above_threshold ]
    }

#}

  }
