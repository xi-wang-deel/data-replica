include: "/looker/views/dbt_playvox/base/playvox_deel__evaluations.view.lkml"

view: +playvox_deel__evaluations {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/03/21;;
## Updated date:11/03/23;;
## Description:' Table with Playvox evaluations aggregated table. ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [ZD_ticket_link, jira_issue_link, agent, workload_name, team_leader, team_name, points, qa_score, is_goal_achieved, evaluator, evaluation_date_date, ]

  }

  set: question_detail {
    fields: [ZD_ticket_link, agent, workload_name, team_leader, team_name, question_name, question_score, question_feedback, question_comment
    ]

  }

  set: section_detail {
    fields: [ZD_ticket_link, agent, workload_name, team_leader, team_name, section_name, section_overall_score, section_performance_percentage ]

  }

  set: risk_score_detail {
    fields: [ZD_ticket_link, jira_issue_link, category_prioritization, evaluation_date_date, tickets.requester_name, requester_organization_postgres_db_details.company_name, tickets.zd_profile_type, tickets.sf_tier, agent_DSAT_impact, public_escalation_risk_score, tickets.solved_date]

  }

#}


########################
#------PARAMETERS------#
########################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    group_label: "Evaluations"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_evaluation_created {
    group_label: "Evaluations"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${evaluation_date_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${evaluation_date_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${evaluation_date_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${evaluation_date_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

  measure: sort_by_risk_score {
    drill_fields: [risk_score_detail*]
    hidden:yes
    sql: 1=1 ;;
  }


  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

 #}

########################
#---CUSTOM DIMENSIONS---#
########################

#{
  dimension: ZD_ticket_link {
    type: number
    group_label: "Evaluations"
    sql: ${zendesk_ticket_id} ;;
    hidden: no
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: jira_issue_link {
    group_label: "Evaluations"
    type: string
    sql: ${jira_issue_key}  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Jira Link"
  }

  dimension: is_evaluation_created_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${evaluation_date_raw} is not null
            and ${evaluation_date_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
  }


  dimension: did_agent_use_improper_language {
    type: yesno
    group_label: "Evaluations"
    sql: iff(${question_name} = 'Did the agent use appropriate language and tone of voice?'
      and ${question_score} in ('0'), true, false);;
    description: "Score 1 or 2 to question: Did the agent use appropriate language and tone of voice?"
  }

  dimension: agent_DSAT_impact {
    type: number
    group_label: "Evaluations"
    value_format: "0.00"
    sql: nullif(100-${qa_score},0);;
    description: "100- Evaluation QA Score"
  }

  dimension: tier_impact {
    type: number
    group_label: "Evaluations"
    sql: case
            when ${tickets.sf_tier} in ('tier_1', 'strategic') then 1.6
            when ${tickets.sf_tier} = 'tier_2' then 2
            when ${tickets.sf_tier} = 'tier_3' then 1.2
            when ${tickets.sf_tier} = 'tier_4' then 1
          else 1
        end;;
    description: "Tier Impact Calculation"
  }

  dimension: profile_type_impact {
    type: number
    group_label: "Evaluations"
    sql: case
            when ${tickets.zd_profile_type} in ('employee', 'direct', 'direct employee') then 1.5
            when ${tickets.zd_profile_type} = 'client' then 2
            when ${tickets.zd_profile_type} = 'contractor' then 1
          else 1
        end;;
    description: "Profile Type Impact Calculation"
  }

  dimension: csat_impact {
    type: number
    group_label: "Evaluations"
    sql: case
            when ${tickets.agent_csat_score} = 1 then 1.6
            when ${tickets.agent_csat_score} = 2 then 1.1
            when ${tickets.agent_csat_score} = 3 then 0.7
          else 1
        end;;
    description: "CSAT Impact Calculation"
  }

  dimension: public_escalation_risk_score {
    type: number
    label: " Public Escalation Risk Score"
    group_label: "Evaluations"
    value_format: "0.00"
    sql: ${agent_DSAT_impact}*${tier_impact}*${profile_type_impact}*${csat_impact};;
    description: "Public Escalation Risk Score Calculation"
  }

  dimension: category_prioritization {
    type: string
    label: " Category Prioritization"
    group_label: "Evaluations"
    sql:
      case
        when ${public_escalation_risk_score}<=56 then 'Low'
        when ${public_escalation_risk_score}<=114 then 'Medium'
        when ${public_escalation_risk_score}<=204 then 'High'
        else 'Extreme'
      end;;
    description: "Category Prioritization"
  }

  dimension_group: agent_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${evaluation_date_raw};;
    description: "The week age between the Agent finished Oboarding and the evaluation creation"
  }



#}

########################
#---CUSTOM MEASURES---#
########################


#{
  measure: count {
    group_label: "Evaluations"
    type: count
    drill_fields: [detail*]
    link: {label: "risk_score_details"  url: "{{ sort_by_risk_score._link }}&sorts=evaluations.public_escalation_risk_score+desc"}
  }

  measure: count {
    type: count
    group_label: "Questions"
    drill_fields: [question_detail*]
  }

  measure: count_distinct_ZD_tickets {
    group_label: "Evaluations"
    type: count_distinct
    sql: ${zendesk_ticket_id} ;;
    drill_fields: [detail*]
  }

  measure: avg_score_per_evaluation {
    group_label: "Evaluations"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${qa_score};;
    drill_fields: [detail*]
  }

  measure: number_of_failed_evaluations {
    group_label: "Evaluations"
    type: count
    filters: {
      field: is_goal_achieved
      value: "NO"
    }
    drill_fields: [detail*]
  }

  measure: number_of_achieved_evaluations {
    group_label: "Evaluations"
    type: count
    filters: {
      field: is_goal_achieved
      value: "YES"
    }
    drill_fields: [detail*]
  }

  measure: failure_rate {
    group_label: "Evaluations"
    type: number
    value_format: "0.0%"
    sql: ${number_of_failed_evaluations}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: avg_amount_of_errors {
    group_label: "Evaluations"
    type: average
    precision: 2
    sql: ${total_errors};;
    drill_fields: [detail*]
  }


  measure: avg_score_per_question {
    group_label: "Questions"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${question_score};;
    drill_fields: [detail*]
  }

  measure: avg_score_per_section {
    group_label: "Sections"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${section_overall_score};;
    drill_fields: [section_detail*]
  }

  measure: avg_performance_per_section {
    group_label: "Sections"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${section_performance_percentage};;
    drill_fields: [section_detail*]
  }

#}

}
