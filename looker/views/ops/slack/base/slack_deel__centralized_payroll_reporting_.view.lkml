view: slack_deel__centralized_payroll_reporting_ {
  sql_table_name:
   -- if dev -- dev_analytics.ops.slack_deel__centralized_payroll_reporting
   -- if prod -- analytics.ops.slack_deel__centralized_payroll_reporting
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/24;;
## Updated date:12/14/24;;
## Description:'This model is for storing data for gsheet monitoring PRMs accuracy controls vs whats reported in Looker. Gsheet documentation link: https://docs.google.com/spreadsheets/d/1txMNb-bFkgheCfVAMpcyrtfp4AzjkBoG2Cq0iGuD_Jc/edit?gid=2013680876#gid=2013680876';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: submission_id {
    label: "Submission ID"
    group_label: "1 - Submission Details"
    #hidden:  yes
    primary_key: yes
    type: number
    sql: ${TABLE}.submission_id ;;
    description: "Google Sheet row number"
  }

  dimension: country_name {
    label: "Country Name"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Name of the country"
  }

  dimension: country_code {
    label: "Country Code"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 letter country code"
  }

  dimension: weekly_highlights {
    label: "Weekly Highlights"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.weekly_highlights ;;
    description: "Weekly highlights reported"
  }

  dimension: weekly_lowlights {
    label: "Weekly Lowlights"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.weekly_lowlights ;;
    description: "Weekly lowlights reported"
  }

  dimension: brief_summary_of_the_risk_root_cause {
    label: "JIRA Risk Root Cause Summary"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.brief_summary_of_the_risk_root_cause ;;
    description: "Brief summary describing the root cause of the risk"
  }

  dimension: assigned_prm_emails {
    label: "Assigned PRM"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.assigned_prm_emails ;;
    description: "Deel email address of the slack user"
  }

  dimension: assigned_regional_leads_list {
    label: "Assigned RL"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.assigned_regional_leads_list ;;
    description: "Deel email of the admin profile"
  }

  dimension: assigned_team_leads_list {
    label: "Assigned TL"
    group_label: "1 - Submission Details"
    type: string
    sql: ${TABLE}.assigned_team_leads_list ;;
    description: "Deel email of the admin profile"
  }


  dimension: zd_total_tickets_resolved {
    label: "Zendesk Solved #"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.zd_total_tickets_resolved ;;
    description: "Total number of Zendesk tickets resolved"
  }

  dimension: zd_frt_pct {
    label: "Zendesk FRT SLA Adherence %"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.zd_frt_pct ;;
    description: "First response time percentage in Zendesk"
  }

  dimension: zd_nrt_pct {
    label: "Zendesk NRT SLA Adherence %"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.zd_nrt_pct ;;
    description: "Next response time percentage in Zendesk"
  }

  dimension: zd_tpt_solved_within_24hs_pct {
    label: "Zendesk TPT SLA Adherence %"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.zd_tpt_solved_within_24hs_pct ;;
    description: "Percentage of tickets solved within 24 hours in Zendesk"
  }

  dimension: zd_tickets_with_csat_higher_than_4_pct {
    label: "Zendesk CSAT Positive %"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.zd_tickets_with_csat_higher_than_4_pct ;;
    description: "Percentage of tickets with a CSAT rating higher than 4 in Zendesk"
  }

  dimension: odp_total_number_of_eor {
    label: "ODP EOR EEs #"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.odp_total_number_of_eor ;;
    description: "Total number of EOR in ODP"
  }

  dimension: odp_total_number_of_gp {
    label: "ODP GP EEs #"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.odp_total_number_of_gp ;;
    description: "Total number of GP in ODP"
  }

  dimension: total_number_of_eor_ees_handled_per_prm {
    label: "EOR EEs x PRM"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.total_number_of_eor_ees_handled_per_prm ;;
    description: "Total number of EOR employees handled per PRM"
  }

  dimension: total_number_of_gp_ees_handled_per_prm {
    label: "GP EEs x PRM"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.total_number_of_gp_ees_handled_per_prm ;;
    description: "Total number of GP employees handled per PRM"
  }

  dimension: total_number_of_risk_events {
    label: "JIRA Risks Events #"
    group_label: "1 - Submission Details"
    type: number
    sql: ${TABLE}.total_number_of_risk_events ;;
    description: "Total number of risk events reported"
  }

  dimension: total_eor_payroll_cycles {
    label: "C - EOR Payroll Cycles #"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.total_eor_payroll_cycles ;;
    description: "The total number of EOR payroll cycles closed within the reporting week, calculated from the `eor_offcycle_payroll_requests` table. This metric is based on payroll events that are in a 'CLOSED' state."
  }

  dimension: total_gp_payroll_cycles {
    label: "C - GP Payroll Cycles #"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.total_gp_payroll_cycles ;;
    description: "The total number of GP payroll cycles completed within the reporting week, calculated from the `fact_offcycle_payroll_requests` table. This metric counts the payroll events that are in a 'COMPLETE' state."
  }

  dimension: pct_csat_score_positive {
    label: "C - ZD CSAT Positive %"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.pct_csat_score_positive ;;
    description: "The percentage of Zendesk tickets with a CSAT score of 4 or 5, calculated from the `zendesk_support_deel__satisfaction_rating` table."
  }

  dimension: tickets_total_solved {
    label: "C - ZD Solved #"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.tickets_total_solved ;;
    description: "The total number of Zendesk tickets solved within the reporting week, calculated from the `zendesk_support_deel__tickets_history_fact` table."
  }

  dimension: pct_requester_wait_time_sla_tpt_tickets_adherence {
    label: "C - ZD TPT SLA Adherence %"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.pct_requester_wait_time_sla_tpt_tickets_adherence ;;
    description: "The percentage of Zendesk tickets where the requester wait time SLA was adhered to, calculated from the `zendesk_support_deel__tickets` table."
  }

  dimension: tickets_pct_first_reply_time_sla_tickets_adherence {
    label: "C - ZD FRT SLA Adherence %"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.tickets_pct_first_reply_time_sla_tickets_adherence ;;
    description: "The percentage of Zendesk tickets where the first reply time SLA was adhered to, calculated from the `zendesk_support_deel__tickets` table."
  }

  dimension: tickets_pct_next_reply_time_sla_instances_adherence {
    label: "C - ZD NRT SLA Adherence %"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.tickets_pct_next_reply_time_sla_instances_adherence ;;
    description: "The percentage of Zendesk tickets where the next reply time SLA was adhered to, calculated from the `zendesk_support_deel__tickets` table."
  }

  dimension: total_jira_risks {
    label: "C - JIRA Risks #"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.total_jira_risks ;;
    description: "The total number of JIRA risk tickets raised for the country payroll team for the specific week."
  }

  dimension: total_active_contracts_eor {
    label: "C - EOR Active Contracts #"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.total_active_contracts_eor ;;
    description: "The total number of active EOR contracts within the reporting week, calculated from the `fact_contracts_activity` table, filtered by the 'eor' contract type group."
  }

  dimension: total_active_contracts_gp {
    label: "C - GP Active Contracts #"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.total_active_contracts_gp ;;
    description: "The total number of active GP contracts within the reporting week, calculated from the `fact_contracts_activity` table, filtered by the 'gp' contract type group."
  }

  dimension: prm_capacity_per_country {
    label: "C - PRM Capacity x Country"
    group_label: "2 - Controls Details"
    #hidden:  yes
    type: number
    sql: ${TABLE}.prm_capacity_per_country ;;
    description: "The PRM capacity per country, calculated based on the distinct number of country assignments per PRM, as defined in the `prms_capacity` CTE."
  }

  dimension: eor_ees_per_prm {
    label: "C - EOR x PRM"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.eor_ees_per_prm ;;
    description: "The number of EOR employees per PRM, calculated as the total active EOR contracts divided by the PRM capacity per country."
  }

  dimension: gp_ees_per_prm {
    label: "C - GP x PRM"
    group_label: "2 - Controls Details"
    type: number
    sql: ${TABLE}.gp_ees_per_prm ;;
    description: "The number of GP employees per PRM, calculated as the total active GP contracts divided by the PRM capacity per country."
  }

  dimension: zd_solved_tickets_delta {
    label: "D - ZD Solved # diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.zd_solved_tickets_delta ;;
    description: "The difference between the total number of tickets resolved in Zendesk and the total number of tickets solved, used to track discrepancies in ticket resolution."
  }

  dimension: zd_frt_delta {
    label: "D - ZD FRT SLA Adherence % diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.zd_frt_delta ;;
    description: "The difference between Zendesk's first reply time SLA and the adherence to the first reply time SLA, used to track performance deviations."
  }

  dimension: zd_nrt_delta {
    label: "D - ZD NRT SLA Adherence % diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.zd_nrt_delta ;;
    description: "The difference between Zendesk's next reply time SLA and the adherence to the next reply time SLA, used to track performance deviations."
  }

  dimension: zd_tpt_delta {
    label: "D - ZD TPT SLA Adherence % diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.zd_tpt_delta ;;
    description: "The difference between Zendesk's solved tickets within 24 hours percentage and the requester's wait time SLA adherence, used to track performance discrepancies."
  }

  dimension: zd_csat_delta {
    label: "D - ZD CSAT Positive diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.zd_csat_delta ;;
    description: "The difference between Zendesk's CSAT score for tickets with a score higher than 4 and the actual CSAT score adherence, used to track performance and customer satisfaction."
  }

  dimension: odp_eor_cycles_delta {
    label: "D - ODP EOR Cycles diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.odp_eor_cycles_delta ;;
    description: "The difference between the total number of EOR payroll cycles and the actual EOR payroll cycles, used to track discrepancies in payroll processing."
  }

  dimension: odp_gp_cycles_delta {
    label: "D - ODP GP Cycles diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.odp_gp_cycles_delta ;;
    description: "The difference between the total number of GP payroll cycles and the actual GP payroll cycles, used to track discrepancies in payroll processing."
  }

  dimension: eor_ees_by_prm_delta {
    label: "D - EOR x PRM diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.eor_ees_by_prm_delta ;;
    description: "The difference between the total number of EOR employees handled per PRM and the expected EOR employees per PRM, used to track discrepancies in employee management."
  }

  dimension: gp_ees_by_prm_delta {
    label: "D - GP x PRM diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.gp_ees_by_prm_delta ;;
    description: "The difference between the total number of GP employees handled per PRM and the expected GP employees per PRM, used to track discrepancies in employee management."
  }

  dimension: jira_risks_delta {
    label: "D - Jira Risks diff"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.jira_risks_delta ;;
    description: "The difference between the total number of risk events in Jira and the total risks, used to track discrepancies in risk event reporting."
  }

  dimension: is_zd_solved_tickets_delta_above_threshold {
    label: "Flag - ZD Solved diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_zd_solved_tickets_delta_above_threshold ;;
    html:
        {% if value == "Yes" %}
        <span style="color: red; font-weight: bold;">Yes</span>
        {% else %}
        <span style="color: green; font-weight: bold;">No</span>
        {% endif %};;
    description: "A boolean flag indicating if the difference between Zendesk's solved tickets and the actual tickets solved exceeds a 3% threshold."
  }

  dimension: is_zd_frt_delta_above_threshold {
    label: "Flag - ZD FRT diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_zd_frt_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between Zendesk's first reply time SLA and the actual adherence exceeds a 3% threshold."
  }

  dimension: is_zd_nrt_delta_above_threshold {
    label: "Flag - ZD NRT diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_zd_nrt_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between Zendesk's next reply time SLA and the actual adherence exceeds a 3% threshold."
  }

  dimension: is_zd_tpt_delta_above_threshold {
    label: "Flag - ZD TPT diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_zd_tpt_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between Zendesk's 24-hour ticket solve percentage and the actual adherence exceeds a 3% threshold."
  }

  dimension: is_zd_csat_delta_above_threshold {
    label: "Flag - ZD CSAT diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_zd_csat_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between Zendesk's CSAT score for tickets with a score higher than 4 and the actual adherence exceeds a 3% threshold."
  }

  dimension: is_odp_eor_cycles_delta_above_threshold {
    label: "Flag - ODP EOR Cycles diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_odp_eor_cycles_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between the total EOR payroll cycles and the actual payroll cycles exceeds a 3% threshold."
  }

  dimension: is_odp_gp_cycles_delta_above_threshold {
    label: "Flag - ODP GP Cycles diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_odp_gp_cycles_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between the total GP payroll cycles and the actual payroll cycles exceeds a 3% threshold."
  }

  dimension: is_eor_ees_by_prm_delta_above_threshold {
    label: "Flag - EOR EEs x PRM diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_eor_ees_by_prm_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between the total number of EOR employees handled per PRM and the expected number of EOR employees per PRM exceeds a 3% threshold."
  }

  dimension: is_gp_ees_by_prm_delta_above_threshold {
    label: "Flag - GP EEs x PRM diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_gp_ees_by_prm_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between the total number of GP employees handled per PRM and the expected number of GP employees per PRM exceeds a 3% threshold."
  }

  dimension: is_jira_risks_delta_above_threshold {
    label: "Flag - Jira Risk diff above threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_jira_risks_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the difference between the total number of risk events in Jira and the actual risk events exceeds a 3% threshold."
  }

  dimension: is_reporting_submission_late {
    label: "Flag - Is Submission Late?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_reporting_submission_late ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "A boolean flag indicating if the submission reporting is late, based on the weekday of the reporting creation date, it is considered late if it was submitted after Tuesday."
  }

  dimension: is_any_delta_above_threshold {
    label: "Flag -  Is Any KPI diff above Threshold?"
    group_label: "3 - Controls Delta"
    type: yesno
    sql: ${TABLE}.is_any_delta_above_threshold ;;
    html:
    {% if value == "Yes" %}
    <span style="color: red; font-weight: bold;">Yes</span>
    {% else %}
    <span style="color: green; font-weight: bold;">No</span>
    {% endif %};;
    description: "This field is a boolean flag that indicates whether any of the KPIs being monitored in the reporting submission have a delta above the defined threshold."
  }


  dimension: total_cases_delta_above_threshold {
    label: "Flag -  Total KPI w/diff above Threshold?"
    group_label: "3 - Controls Delta"
    type: number
    sql: ${TABLE}.total_cases_delta_above_threshold ;;
    description: "This field represents the total count of KPIs in the reporting submission where the delta is above the defined threshold."
  }


  dimension_group: submission_week {
    label: "Submitted"
    group_label: "0 - Submitted At Timeframes"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.submission_week ;;
    description: "Week for which the PRM has submitted the report"
  }

  dimension_group: reporting_created_at {
    label: "Created"
    group_label: "0 - Created At Timeframes"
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
    sql: ${TABLE}.reporting_created_at ;;
    description: "Timestamp of when the report was created"
  }

#}

}
