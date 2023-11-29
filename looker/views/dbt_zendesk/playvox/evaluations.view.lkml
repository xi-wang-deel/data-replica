view: evaluations {
  sql_table_name: "DBT_PLAYVOX"."PV_EVALUATIONS"
  ;;

  dimension: zendesk_ticket_id {
    hidden: yes
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."ZENDESK_TICKET_ID" ;;
  }

  dimension: ZD_ticket_link {
    type: number
    group_label: "Evaluations"
    sql: ${zendesk_ticket_id} ;;
    hidden: no
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: jira_issue_key {
    hidden: yes
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."JIRA_ISSUE_KEY_ID" ;;
  }

  dimension: jira_issue_link {
    group_label: "Evaluations"
    type: string
    sql: ${jira_issue_key}  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Jira Link"
  }

  dimension: evaluation_id {
    type: string
    hidden: no
    primary_key: yes
    group_label: "Evaluations"
    sql: ${TABLE}."EVALUATION_ID" ;;
  }

  dimension: scorecard_id {
    type: string
    hidden: yes
    group_label: "Evaluations"
    sql: ${TABLE}."SCORECARD_ID" ;;
  }

  dimension: agent_id {
    hidden:  yes
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_ID" ;;
  }

  dimension: agent {
    label: "Agent Name"
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT" ;;
  }

  dimension: support_team_lead {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."SUPPORT_TEAM_LEAD" ;;
  }

  dimension: pod_affiliation {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."POD_AFFILIATION" ;;
  }

  dimension: agent_age {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_AGE" ;;
  }

  dimension_group: agent_cohort {
    type: time
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_COHORT" ;;
  }

  dimension: agent_cohort_flag {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_COHORT_FLAG" ;;
  }

  dimension_group: agent_cohort_starting_flag {
    type: time
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_COHORT_STARTING_FLAG" ;;
  }

  dimension_group: agent_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${evaluation_date_raw};;
    description: "The week age between the Agent finished Oboarding and the evaluation creation"
  }

  dimension: team_leader_id {
    hidden:  yes
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."TEAM_LEADER_ID" ;;
  }

  dimension: team_leader {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."TEAM_LEADER" ;;
  }

  dimension: team_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."TEAM_NAME" ;;
  }

  dimension: evaluator {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."EVALUATOR" ;;
  }

  dimension: monitor_id {
    hidden:  yes
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."MONITOR_ID" ;;
  }

  dimension: workload_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."WORKLOAD_NAME" ;;
  }

  dimension: evaluation_time {
    type: number
    value_format: "[hh]:mm:ss"
    group_label: "Evaluations"
    sql: ${TABLE}."EVALUATION_TIME" / 86400.0 ;;
  }

  dimension_group: evaluation_date {
    type: time
    label: "Evaluation Created At"
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}."EVALUATION_DATE" ;;
  }

  dimension_group: evaluation_updated_date {
    type: time
    label: "Evaluation Completed At"
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}."EVALUATION_UPDATED_DATE" ;;
  }

  dimension: signed_date {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."SIGNED_DATE" ;;
  }

  dimension: is_evaluation_signed {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_EVALUATION_SIGNED" = 'YES';;
  }

  dimension: points {
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."POINTS" ;;
  }

  dimension: qa_score {
    type: number
    value_format: "0.00"
    group_label: "Evaluations"
    sql: ${TABLE}."QA_SCORE" ;;
  }

  dimension: scorecard_goal {
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."SCORECARD_GOAL" ;;
  }

  dimension: is_goal_achieved {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_GOAL_ACHIEVED" = 'YES';;
  }

  dimension: is_evaluation_achieved {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_EVALUATION_SIGNED" = 'YES' ;;
  }

  dimension: evaluation_general_feedback {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."FEEDBACK" ;;
  }

  dimension: total_errors {
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."TOTAL_ERRORS" ;;
  }

  dimension: scorecard_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."SCORECARD_NAME" ;;
  }

  dimension: is_qa_scorecard {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_QA_SCORECARD";;
  }

  dimension: deel_department {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."DEEL_DEPARTMENT" ;;
  }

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

  ######### CUSTOM DIMENSIONS ################

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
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
    sql: iff(${questions.question_name} = 'Did the agent use appropriate language and tone of voice?'
          and ${questions.question_score} in ('0'), true, false);;
    description: "Score 1 or 2 to question: Did the agent use appropriate language and tone of voice?"
  }

  dimension: agent_DSAT_impact {
    type: number
    group_label: "Evaluations"
    value_format: "0.00"
    sql: nullif(100-${evaluations.qa_score},0);;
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

  ######### MEASURES ################

    measure: count {
      type: count
      group_label: "Evaluations"
      drill_fields: [detail*]
      link: {label: "risk_score_details"  url: "{{ sort_by_risk_score._link }}&sorts=evaluations.public_escalation_risk_score+desc"}
    }##test

    measure: count_distinct_ZD_tickets {
      type: count_distinct
      #group_label: "Evaluations"
      sql: ${zendesk_ticket_id} ;;
      drill_fields: [detail*]
    }


    measure: avg_score_per_evaluation {
      type: average
      precision: 2
      value_format: "0.0"
      #group_label: "Evaluations"
      sql: ${qa_score};;
      drill_fields: [detail*]
    }

    measure: number_of_failed_evaluations {
      type: count
      #group_label: "Evaluations"
      filters: {
        field: is_goal_achieved
        value: "NO"
      }
      drill_fields: [detail*]
    }

    measure: number_of_achieved_evaluations {
      type: count
      #group_label: "Evaluations"
      filters: {
        field: is_goal_achieved
        value: "YES"
      }
      drill_fields: [detail*]
    }

  measure: failure_rate {
    type: number
    value_format: "0.0%"
    #group_label: "Evaluations"
    sql: ${number_of_failed_evaluations}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: avg_amount_of_errors {
    type: average
    precision: 2
    #group_label: "Evaluations"
    sql: ${total_errors};;
    drill_fields: [detail*]
  }




  ######### SETS ################

    set: detail {
      fields: [ZD_ticket_link, jira_issue_link, agent, workload_name, team_leader, team_name, points, qa_score, is_goal_achieved, evaluator, evaluation_date_date, ]

    }

  set: risk_score_detail {
    fields: [ZD_ticket_link, jira_issue_link, category_prioritization, evaluation_date_date, tickets.requester_name, requester_organization_postgres_db_details.company_name, tickets.zd_profile_type, tickets.sf_tier, agent_DSAT_impact, public_escalation_risk_score, tickets.solved_date]

  }

  measure: sort_by_risk_score {
    drill_fields: [risk_score_detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  }
