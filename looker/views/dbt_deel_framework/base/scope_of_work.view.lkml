view: scope_of_work {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_framework.scope_of_work
    -- if prod -- analytics.dbt_deel_framework.scope_of_work
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/06/23;;
## Updated date:12/06/23;;
## Description:'Main view for scope of work feature';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: scope_of_work_id {
    type: number
    primary_key: yes
    group_label: "Unique key"
    sql: ${TABLE}.scope_of_work_id ;;
    description: "PK of the table"
  }

  dimension: team_id {
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.team_id ;;
    description: "Reference to the team table, filled when created by a client"
  }

  dimension: profile_id {
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.profile_id ;;
    description: "The id associated with one of the users' profiles which can only be associated
    with a single user_id. This id is only used in the back-end of the app. This is filled when created by a contractor"
  }

  dimension: creator_profile_id {
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.creator_profile_id ;;
    description: ""
  }

  dimension: updater_profile_id {
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.updater_profile_id ;;
    description: ""
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    group_label: "SOW information"
    description: "Title of the sow"
  }

  dimension: content {
    type: string
    sql: ${TABLE}.content ;;
    group_label: "SOW information"
    description: "Content of the sow"
  }

  dimension_group: created_at {
    type: time
    group_label: "SOW information"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date when the sow was created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "SOW information"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date when the sow was updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
