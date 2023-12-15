include: "/looker/views/dbt_jira/base/fact_jira_issue_links.view.lkml"

view: +fact_jira_issue_links {

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;

#}


##################
#----MEASURES----#
##################

#{


  measure: count_related_issues {
    type: count_distinct
    sql: ${related_issue_id} ;;
    description: "Distinct count of related issues"

  }

  measure: count_related_gm_issues {
    type: sum
    sql:
      case
        when ${related_issue_project_key} = 'GM' then 1
        else 0
      end ;;
    description: "Sum of related Global Mobility issues (Project_key = GM)"

  }
#}

}
