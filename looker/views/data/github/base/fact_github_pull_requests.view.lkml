view: fact_github_pull_requests {
  view_label: "Pull Requests"
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_github_pull_requests
   -- if prod -- analytics.data_internal.fact_github_pull_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'SIMON_CHAMI' ;;
## Created date:08/07/25;;
## Updated date:08/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pull_request_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.pull_request_id ;;
    description: "The unique identifier of the pull request."
  }

  dimension: issue_number {
    type: number
    sql: ${TABLE}.issue_number ;;
    description: "Sequential issue number within the repository."
  }

  dimension: repository_id {
    type: number
    hidden: yes
    sql: ${TABLE}.repository_id ;;
    description: "Unique identifier for the repository."
  }

  dimension: repository_name {
    type: string
    sql: ${TABLE}.repository_name ;;
    description: "Short name of the repository."
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "Title of the issue."
  }

  dimension: body {
    type: string
    sql: ${TABLE}.body ;;
    description: "Body content or description of the issue."
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "The state of the issue (e.g., 'open', 'closed')."
  }

  dimension: has_ever_been_active_in_cursor {
    type: yesno
    group_label: "PR Author"
    sql: ${TABLE}.has_ever_been_active_in_cursor ;;
    description: "Boolean indicating whether the pull request author has been active on Cursor before and up to the pull request creation date."
  }

  dimension: head_ref {
    type: string
    sql: ${TABLE}.head_ref ;;
    description: "Name of the head branch for the pull request."
  }

  dimension: base_ref {
    type: string
    sql: ${TABLE}.base_ref ;;
    description: "Name of the base branch for the pull request."
  }

  dimension: is_active_on_cursor_on_pr_creation {
    type: yesno
    group_label: "PR Author"
    sql: ${TABLE}.is_active_on_cursor_on_pr_creation ;;
    description: "Boolean indicating whether the pull request is active on Cursor on the pull request creation date."
  }

  dimension: is_draft {
    type: yesno
    sql: ${TABLE}.is_draft ;;
    description: "Boolean indicating whether the pull request is in draft status."
  }

  dimension: is_dev {
    type: yesno
    sql: ${TABLE}.is_dev ;;
    description: "is the PR made on dev or prod"
  }

  dimension: jira_issue_key {
    type: string
    sql: ${TABLE}.jira_issue_key ;;
    description: "Parsed jira key from the title when present (e.g., abc-123)."
  }

  dimension: labels {
    type: string
    sql: ${TABLE}.labels ;;
    description: "The name of the label (e.g., 'bug', 'enhancement')."
  }

  dimension: root_folder_list {
    type: string
    sql: ${TABLE}.root_folder_list ;;
    description: "array of top-level folders touched by the pull request"
  }

  dimension: n_authors {
    label: "Number of authors in the PR."
    type: number
    sql: ${TABLE}.n_authors ;;
    description: "Number of authors on the pull request (excluding merge commits)."
  }

  dimension: n_commits {
    label: "Number of commits in the PR."
    type: number
    sql: ${TABLE}.n_commits ;;
    description: "Number of commits on the pull request (excluding merge commits)."
  }

  dimension: lines_added {
    type: number
    group_label: "Lines changed"
    sql: ${TABLE}.lines_added ;;
    description: "Number of lines added to the file in the pull request."
  }

  dimension: lines_changed {
    type: number
    group_label: "Lines changed"
    sql: ${TABLE}.lines_changed ;;
    description: "Total number of changes (additions + deletions) made to the file in the pull request."
  }

  dimension: lines_deleted {
    type: number
    group_label: "Lines changed"
    sql: ${TABLE}.lines_deleted ;;
    description: "Number of lines added to the file in the pull request."
  }

  dimension: tsx_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.tsx_files_changed ;;
    description: "number of tsx files changed in the pull request"
  }

  dimension: js_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.js_files_changed ;;
    description: "number of js files changed in the pull request"
  }

  dimension: ts_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.ts_files_changed ;;
    description: "number of ts files changed in the pull request"
  }

  dimension: json_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.json_files_changed ;;
    description: "number of json files changed in the pull request"
  }

  dimension: sql_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.sql_files_changed ;;
    description: "number of sql files changed in the pull request"
  }

  dimension: md_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.md_files_changed ;;
    description: "number of markdown files changed in the pull request"
  }

  dimension: jsx_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.jsx_files_changed ;;
    description: "number of jsx files changed in the pull request"
  }

  dimension: py_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.py_files_changed ;;
    description: "number of python files changed in the pull request"
  }

  dimension: lkml_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.lkml_files_changed ;;
    description: "number of lkml files changed in the pull request"
  }

  dimension: lookml_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.lookml_files_changed ;;
    description: "number of lookml files changed in the pull request"
  }

  dimension: yml_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.yml_files_changed ;;
    description: "number of yml files changed in the pull request"
  }

  dimension: yaml_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.yaml_files_changed ;;
    description: "number of yaml files changed in the pull request"
  }

  dimension: html_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.html_files_changed ;;
    description: "number of yaml files changed in the pull request"
  }

  dimension: css_files_changed {
    type: number
    group_label: "Changes by file type"
    sql: ${TABLE}.css_files_changed ;;
    description: "number of yaml files changed in the pull request"
  }

  dimension: tsx_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.tsx_lines_added ;;
    description: "total tsx additions (lines added) in the pull request."
  }

  dimension: js_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.js_lines_added ;;
    description: "total js additions (lines added) in the pull request."
  }

  dimension: ts_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.ts_lines_added ;;
    description: "total ts additions (lines added) in the pull request."
  }

  dimension: json_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.json_lines_added ;;
    description: "total json additions (lines added) in the pull request."
  }

  dimension: sql_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.sql_lines_added ;;
    description: "total sql additions (lines added) in the pull request."
  }

  dimension: md_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.md_lines_added ;;
    description: "total markdown additions (lines added) in the pull request."
  }

  dimension: jsx_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.jsx_lines_added ;;
    description: "total jsx additions (lines added) in the pull request."
  }

  dimension: py_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.py_lines_added ;;
    description: "total python additions (lines added) in the pull request."
  }

  dimension: lkml_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.lkml_lines_added ;;
    description: "total lkml additions (lines added) in the pull request."
  }

  dimension: lookml_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.lookml_lines_added ;;
    description: "total lookml additions (lines added) in the pull request."
  }

  dimension: yml_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.yml_lines_added ;;
    description: "total yml additions (lines added) in the pull request."
  }

  dimension: yaml_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.yaml_lines_added ;;
    description: "total yaml additions (lines added) in the pull request."
  }

  dimension: html_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.html_lines_added ;;
    description: "total html additions (lines added) in the pull request."
  }

  dimension: css_lines_added {
    type: number
    group_label: "Lines Added by File Type"
    sql: ${TABLE}.css_lines_added ;;
    description: "total css additions (lines added) in the pull request."
  }

  dimension: is_merged {
    type: yesno
    sql: ${TABLE}.is_merged ;;
    description: "Boolean indicating whether the pull request is merged."
  }

  dimension: user_cursor_usage_30day_percentile_rank {
    type: number
    hidden: yes
    group_label: "PR Author"
    sql: ${TABLE}.user_cursor_usage_30day_percentile_rank ;;
    description: "Percentile rank of the user in the past 30 rolling days based on AI Lines Added on Cursor"
  }

  dimension_group: created_at {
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
    description: "Timestamp of when the pull request was created."
  }

  dimension_group: updated_at {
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
    description: "Timestamp of the last update to the pull request."
  }

  dimension_group: closed_at {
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
    sql: ${TABLE}.closed_at ;;
    description: "Timestamp of when the pull request was closed, if applicable."
  }

  dimension_group: merged_at {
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
    sql: ${TABLE}.merged_at ;;
    description: "Timestamp when the issue was merged."
  }

  dimension_group: issue_closed_at {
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
    sql: ${TABLE}.issue_closed_at ;;
    description: "Timestamp when the issue was closed."
  }

  dimension_group: first_commit_at{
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
    sql: ${TABLE}.first_commit_at ;;
    description: "Timestamp of the first commit on the pull request."
  }

  dimension: pr_author_id {
    type: string
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_id ;;
    description: "Github user ID corresponding to the author of the pull request."
  }

  dimension: pr_author_name {
    type: string
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_name ;;
    description: "Name of the author of the pull request."
  }

  dimension: pr_author_email {
    type: string
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_email ;;
    description: "Email of the author of the pull request."
  }

  dimension: pr_author_team {
    type: string
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_team ;;
    description: "The team the pull request author belongs to within the organization."
  }

  dimension: pr_author_deparment {
    type: string
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_department ;;
    description: "The department the pull request author belongs to within the organization."
  }

  dimension: pr_author_job_title {
    type: string
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_job_title ;;
    description: "The job title of the pull request author."
  }

  dimension: pr_author_is_active {
    type: yesno
    group_label: "PR Author"
    sql: ${TABLE}.pr_author_is_active ;;
    description: "Boolean indicating if the author is currently active in the organization."
  }

  dimension: authors_contributions {
    type: string
    sql: ${TABLE}.authors_contributions ;;
    description: "Array of objects containing details about each author's contributions to the pull request."
    hidden: yes
  }

  #}
}

view: authors_contributions {
  view_label: "Commit Author Contributions"

  dimension: author_user_id {
    type: string
    sql: ${TABLE}.value:author_user_id ;;
    description: "Unique identifier for the GitHub user who authored commits in this PR."
    hidden: yes
  }

  dimension: author_name {
    type: string
    sql: ${TABLE}.value:author_name::string ;;
    description: "Full name of the GitHub user who authored commits in this PR."
  }

  dimension: author_email {
    type: string
    sql: ${TABLE}.value:author_email::string ;;
    description: "Email address of the GitHub user who authored commits in this PR."
  }

  dimension: author_team {
    type: string
    sql: ${TABLE}.value:author_team::string ;;
    description: "Team name of the GitHub user who authored commits in this PR."
  }

  dimension: author_department {
    type: string
    sql: ${TABLE}.value:author_department::string ;;
    description: "Department of the GitHub user who authored commits in this PR."
  }

  dimension: author_job_title {
    type: string
    sql: ${TABLE}.value:author_job_title::string ;;
    description: "Job title of the GitHub user who authored commits in this PR."
  }

  dimension: author_is_active {
    type: yesno
    sql: ${TABLE}.value:author_is_active::boolean ;;
    description: "Boolean indicating if the author is currently an active employee."
  }

  dimension: author_n_commits {
    type: number
    sql: ${TABLE}.value:author_n_commits ;;
    description: "Number of commits made by this author in the PR."
  }

  dimension: lines_added {
    type: number
    sql: ${TABLE}.value:lines_added ;;
    description: "Number of lines added by this author in the PR."
  }

  dimension: lines_changed {
    type: number
    sql: ${TABLE}.value:lines_changed ;;
    description: "Total number of lines changed (added + deleted) by this author in the PR."
  }

  dimension: lines_deleted {
    type: number
    sql: ${TABLE}.value:lines_deleted ;;
    description: "Number of lines deleted by this author in the PR."
  }
}
