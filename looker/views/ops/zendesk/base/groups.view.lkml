include: "groups.view.lkml"


view: groups {
  sql_table_name:
    -- if dev -- dev_analytics.zendesk.zendesk_support_deel__groups
    -- if prod -- analytics.zendesk.zendesk_support_deel__groups
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Groups base table;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    primary_key: yes
    label: "Group ID"
    group_label: "Group"
    type: number
    sql: ${TABLE}.group_id ;;
    description: "Automatically assigned when creating groups"
  }


  dimension_group: created {
    hidden: yes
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
    sql: ${TABLE}.created_at ;;
    description: "The time the group was created"
  }

  # dimension: deleted {
  #   type: yesno
  #   sql: ${TABLE}.deleted ;;
  #   description: "Deleted groups get marked as such"
  # }

  dimension: name {
    label: "Group Name"
    group_label: "Group"
    type: string
    sql: ${TABLE}.name ;;
    description: "The name of the group"
  }

  dimension: group_category {
    label: "Group Category"
    group_label: "Group"
    type: string
    sql: ${TABLE}.group_category ;;
    description: "The Custom Category assigned to the group"
  }

  dimension: group_subcategory {
    label: "Group Subcategory"
    group_label: "Group"
    type: string
    sql: ${TABLE}.group_subcategory ;;
    description: "The Custom Subcategory assigned to the group"
  }

  dimension: group_level {
    label: "Group Level"
    group_label: "Group"
    type: string
    sql: ${TABLE}.group_level ;;
    description: "The Custom Level assigned to the group"
  }

  dimension_group: updated {
    hidden: yes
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
    sql: ${TABLE}.updated_at ;;
    description: "The time of the last update of the group"
  }

 #dimension: url {
 #  type: string
 #  sql: ${TABLE}.url ;;
 #  description: "The API URL of this group"
 #}

#}

# measure: count {
#   type: count
#   drill_fields: [id, name, groups_members.count, organizations.count, tickets.count]
# }
}
