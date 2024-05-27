include: "/looker/views/dbt_marketing/base/sales_activities_daily.view.lkml"


view: +sales_activities_daily {

  measure: win_rate {
    group_label: "Opportunity Closure"
    label: "% Opportunity Win Rate"
    type: number
    sql: ${num_opportunities_closed_won} / nullif(${num_opportunities_closed_won} + ${num_opportunities_closed_lost}, 0)  ;;
    value_format_name: percent_1
  }

  measure: calls_answered_rate {
    group_label: "Activities"
    label: "% Calls Answered Rate"
    type: number
    sql: ${num_calls_answered} / nullif(${num_calls}, 0)  ;;
    value_format_name: percent_1
  }

  measure: meetings_held_rate {
    group_label: "Activities"
    label: "% Meetings Held Rate"
    type: number
    sql: (${num_meetings} - ${num_meetings_no_show}) / nullif(${num_meetings}, 0)  ;;
    value_format_name: percent_1
  }

  measure: avg_sales_cycle_days{
    hidden: yes
    group_label: "Opportunity Closure"
    label: "Average Sales Cycle Days"
    type: number
    sql: ${total_sales_cycle_days} / nullif(${num_opportunities_closed_won} + ${num_opportunities_closed_lost}, 0) ;;
    value_format_name: percent_1
  }

  measure: total_pipeline_expected_to_close {
    group_label: "Opportunity Closure"
    label: "$ MRR Pipeline Expected to Close"
    type: number
    sql: ${eor_mrr_pipeline_expected_to_close} + ${gp_mrr_pipeline_expected_to_close} + ${ic_mrr_pipeline_expected_to_close} + ${peo_mrr_pipeline_expected_to_close}
    + ${shd_mrr_pipeline_expected_to_close} + ${usp_mrr_pipeline_expected_to_close} + ${dhr_mrr_pipeline_expected_to_close} + ${eng_mrr_pipeline_expected_to_close}
    + ${mob_mrr_pipeline_expected_to_close} ;;
    value_format_name: usd_0
  }

  measure: total_mrr_pipeline_not_closed {
    group_label: "Opportunity Closure"
    label: "$ MRR Pipeline Not Yet Closed"
    type: number
    sql: ${eor_mrr_pipeline_not_closed} + ${gp_mrr_pipeline_not_closed} + ${ic_mrr_pipeline_not_closed} + ${peo_mrr_pipeline_not_closed}
      + ${shd_mrr_pipeline_not_closed} + ${usp_mrr_pipeline_not_closed} + ${dhr_mrr_pipeline_not_closed}
      + ${eng_mrr_pipeline_not_closed} + ${mob_mrr_pipeline_not_closed};;
    value_format_name: usd_0
  }

  measure: email_reply_rate {
    group_label: "Activities"
    label: "% Email Reply Rate"
    type: number
    sql: ${num_emails_responded_outreach} / nullif(${num_emails_sent_outreach}, 0) ;;
    description: "Number of email responses divided by number of emails sent. Note: can be more than 100%, as responses get recorded at the time when they're sent, not when the initial email was"
    value_format_name: percent_1
  }

}
