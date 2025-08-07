include: "../base/fact_github_pull_requests.view.lkml"

view: +fact_github_pull_requests {

##################
#---- model MEASURES----#
##################

  measure: count_pull_requests {
    type: count
    description: "Total number of pull requests"
  }

  measure: total_commits {
    type: sum
    sql: ${n_commits} ;;
    description: "Total number of commits across all pull requests"
  }

  measure: total_lines_added {
    type: sum
    sql: ${lines_added} ;;
    description: "Total number of lines added across all pull requests"
  }

  measure: total_lines_changed {
    type: sum
    sql: ${lines_changed} ;;
    description: "Total number of lines changed across all pull requests"
  }

  measure: total_lines_deleted {
    type: sum
    sql: ${lines_deleted} ;;
    description: "Total number of lines deleted across all pull requests"
  }

  # File type change measures
  measure: total_tsx_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${tsx_files_changed} ;;
    description: "Total number of TSX files changed across all pull requests"
  }

  measure: total_js_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${js_files_changed} ;;
    description: "Total number of JS files changed across all pull requests"
  }

  measure: total_ts_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${ts_files_changed} ;;
    description: "Total number of TS files changed across all pull requests"
  }

  measure: total_json_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${json_files_changed} ;;
    description: "Total number of JSON files changed across all pull requests"
  }

  measure: total_sql_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${sql_files_changed} ;;
    description: "Total number of SQL files changed across all pull requests"
  }

  measure: total_md_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${md_files_changed} ;;
    description: "Total number of Markdown files changed across all pull requests"
  }

  measure: total_jsx_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${jsx_files_changed} ;;
    description: "Total number of JSX files changed across all pull requests"
  }

  measure: total_py_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${py_files_changed} ;;
    description: "Total number of Python files changed across all pull requests"
  }

  measure: total_lkml_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${lkml_files_changed} ;;
    description: "Total number of LKML files changed across all pull requests"
  }

  measure: total_lookml_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${lookml_files_changed} ;;
    description: "Total number of LookML files changed across all pull requests"
  }

  measure: total_yml_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${yml_files_changed} ;;
    description: "Total number of YML files changed across all pull requests"
  }

  measure: total_yaml_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${yaml_files_changed} ;;
    description: "Total number of YAML files changed across all pull requests"
  }

  measure: total_html_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${html_files_changed} ;;
    description: "Total number of HTML files changed across all pull requests"
  }

  measure: total_css_files_changed {
    type: sum
    group_label: "File Changes by File Type"
    sql: ${css_files_changed} ;;
    description: "Total number of CSS files changed across all pull requests"
  }

  measure: total_tsx_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${tsx_lines_added} ;;
    description: "Total number of TSX lines added across all pull requests"
  }

  measure: total_js_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${js_lines_added} ;;
    description: "Total number of JS lines added across all pull requests"
  }

  measure: total_ts_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${ts_lines_added} ;;
    description: "Total number of TS lines added across all pull requests"
  }

  measure: total_json_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${json_lines_added} ;;
    description: "Total number of JSON lines added across all pull requests"
  }

  measure: total_sql_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${sql_lines_added} ;;
    description: "Total number of SQL lines added across all pull requests"
  }

  measure: total_md_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${md_lines_added} ;;
    description: "Total number of Markdown lines added across all pull requests"
  }

  measure: total_jsx_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${jsx_lines_added} ;;
    description: "Total number of JSX lines added across all pull requests"
  }

  measure: total_py_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${py_lines_added} ;;
    description: "Total number of Python lines added across all pull requests"
  }

  measure: total_lkml_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${lkml_lines_added} ;;
    description: "Total number of LKML lines added across all pull requests"
  }

  measure: total_lookml_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${lookml_lines_added} ;;
    description: "Total number of LookML lines added across all pull requests"
  }

  measure: total_yml_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${yml_lines_added} ;;
    description: "Total number of YML lines added across all pull requests"
  }

  measure: total_yaml_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${yaml_lines_added} ;;
    description: "Total number of YAML lines added across all pull requests"
  }

  measure: total_html_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${html_lines_added} ;;
    description: "Total number of HTML lines added across all pull requests"
  }

  measure: total_css_lines_added {
    type: sum
    group_label: "Lines Added by File Type"
    sql: ${css_lines_added} ;;
    description: "Total number of CSS lines added across all pull requests"
  }
}

view: +authors_contributions {

##################
#---- model MEASURES----#
##################

  # Hide change-related dimensions
  dimension: author_n_commits { 
    hidden: yes 
    }
  dimension: lines_added { 
    hidden: yes 
    }
  dimension: lines_changed { 
    hidden: yes 
    }
  dimension: lines_deleted { 
    hidden: yes 
    }

  measure: count_authors {
    type: count_distinct
    sql: ${author_user_id} ;;
    description: "Total number of unique authors"
  }

  measure: total_author_commits {
    type: sum
    sql: ${author_n_commits} ;;
    description: "Total number of commits by authors"
  }

  measure: total_author_lines_added {
    type: sum
    sql: ${lines_added} ;;
    description: "Total number of lines added by authors"
  }

  measure: total_author_lines_changed {
    type: sum
    sql: ${lines_changed} ;;
    description: "Total number of lines changed by authors"
  }

  measure: total_author_lines_deleted {
    type: sum
    sql: ${lines_deleted} ;;
    description: "Total number of lines deleted by authors"
  }
}
