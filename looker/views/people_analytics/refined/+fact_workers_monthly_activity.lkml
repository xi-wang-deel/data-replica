include: "/looker/views/people_analytics/base/fact_workers_monthly_activity.view.lkml"

view: +fact_workers_monthly_activity {
  dimension: total_monthly_compensation_estimated_usd {
    hidden:  yes
  }

  dimension: total_on_target_bonus_monthly_usd {
    hidden:  yes
  }

  dimension: total_on_target_commission_monthly_usd {
    hidden:  yes
  }

  dimension: total_ote_usd {
    hidden:  yes
  }

  dimension: total_benefits_plan_cost_usd {
    hidden:  yes
  }

  dimension: total_worker_cost_usd_estimated {
    hidden:  yes
  }

  dimension: total_active_workers {
    hidden:  yes
  }

  dimension: total_hired_workers {
    hidden:  yes
  }

  dimension: total_terminated_workers {
    hidden:  yes
  }

  dimension: total_whole_month_workers {
    hidden:  yes
  }

  dimension: total_changed_job_titles {
    hidden:  yes
  }

  dimension: total_key_hires {
    hidden:  yes
  }

  measure: sum_total_active_workers {
    label: "Total Active Workers"
    type: sum
    sql: ${total_active_workers} ;;
    description: "The total Active Workers. An active worker is a worker who was active on the first day of a month"
    
  }
  
  measure: sum_total_hired_workers{
    label: "Total Hired Workers"
    type: sum
    sql: ${total_hired_workers} ;;
    description: "The total Hired Workers. A hired worker is a worker that joined Deel on any day of the month"
    
  }
  
  measure: sum_total_terminated_workers {
    label: "Total Terminated Workers"
    type: sum
    sql: ${total_terminated_workers} ;;
    description: "The total Terminated Workers. A terminated worker is a worker that left Deel on any day of the month"
    
  }
  
  
  measure: sum_ote_usd {
    type: sum
    sql: ${total_ote_usd};;
    value_format_name: usd
    description: "The total OTE in USD"
  }
  
  measure: sum_worker_cost_usd_estimated {
    type: sum
    sql: ${total_worker_cost_usd_estimated};;
    value_format_name: usd
    description: "The total Worker Cost in USD. It's calculated as: OTE * FLC multiplier + Benefits"
  }
  
  measure: sum_benefits_plan_cost_usd {
    type: sum
    sql: ${total_benefits_plan_cost_usd};;
    value_format_name: usd
    description: "The total Benefits Plan Cost in USD. It is a fixed amount per worker, not related to their OTE or base compensation"
  }
  
  measure: sum_on_target_bonus_monthly_usd {
    type: sum
    sql: ${total_on_target_bonus_monthly_usd};;
    value_format_name: usd
    description: "The total Bonus value in USD"
  }
  
  measure: sum_on_target_commission_monthly_usd {
    type: sum
    sql: ${total_on_target_commission_monthly_usd};;
    value_format_name: usd
    description: "The total Commission value in USD"
  }
  
  measure: sum_monthly_compensation_estimated_usd {
    type: sum
    sql: ${total_monthly_compensation_estimated_usd};;
    value_format_name: usd
    description: "The total Compensation value in USD"
  }
  

}
