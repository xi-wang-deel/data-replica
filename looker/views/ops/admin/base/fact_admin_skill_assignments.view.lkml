view: fact_admin_skill_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_admin_skill_assignments
   -- if prod -- analytics.ops.fact_admin_skill_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:01/02/25;;
## Updated date:01/02/25;;
## Description:'View that contains all skills assigned to profiles';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: admin_profile_skill_id {
    type: string
    sql: ${TABLE}.admin_profile_skill_id ;;
    primary_key: yes
    description: "ID of the profile skill assigned to a profile in Deel Admin."
  }

  dimension: admin_profile_id {
    type: string
    sql: ${TABLE}.admin_profile_id ;;
    description: "ID of the profile in Deel Admin."
  }

  dimension: skill_id {
    type: string
    sql: ${TABLE}.skill_id ;;
    description: "ID of the skill associated with the profile in Deel Admin."
  }

  dimension: skill_option_id {
    type: string
    sql: ${TABLE}.skill_option_id ;;
    description: "ID of the skill option associated with the profile in Deel Admin."
  }

  dimension: skill_name {
    type: string
    sql: ${TABLE}.skill_name ;;
    description: "Name of the skill e.g. `Recruitment and Interviewing`, `Performance Management` or `Contract Amendments` etc."
  }

  dimension: skill_type {
    type: string
    sql: ${TABLE}.skill_type ;;
    description: "Type of the skill, e.g. `compliance`, `sub_compliance`, `country` or `language`."
  }

  dimension: skill_description {
    type: string
    sql: ${TABLE}.skill_description ;;
    description: "Description of the skill."
  }

  dimension: skill_group_name {
    type: string
    sql: ${TABLE}.skill_group_name ;;
    description: "Name of skill group e.g. `Compliance`, `Payroll`, `Tech Ops` etc."
  }

  dimension: skill_option_name {
    type: string
    sql: ${TABLE}.skill_option_name ;;
    description: "Name of the skill option e.g. if compliance related, can be `Contracts`, `Employment Terms`, `Social Security & Taxes` etc."
  }

  dimension_group: profile_skill_assigned_at {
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
    sql: ${TABLE}.profile_skill_assigned_at ;;
    description: "Timestamp for when the skill was assigned to a profile in Deel Admin."
  }

  dimension_group: profile_skill_updated_at {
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
    sql: ${TABLE}.profile_skill_updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

}
