include: "../base/fact_github_pull_requests.view.lkml"

view: +fact_github_pull_requests {
  drill_fields: [issue_number, title, repository_name, created_at_date, merged_at_date, closed_at_date, n_commits, n_authors, lines_added]

##################
#---DIMENSIONS---#
##################
  dimension: user_cursor_usage_30day_percentile_rank_category {
    type: string
    group_label: "PR Author"
    label: "PR Author Cursor Usage 30-day Percentile Rank Category"
    sql: case
          when ${user_cursor_usage_30day_percentile_rank} is null then '5. Not active on Cursor'
          when ${user_cursor_usage_30day_percentile_rank} <= 0.25 then '4. Bottom 25%'
          when ${user_cursor_usage_30day_percentile_rank} <= 0.5 then '3. Between 25-50%'
          when ${user_cursor_usage_30day_percentile_rank} <= 0.75 then '2. Between 50-75%'
          else '1. Top 25%'
        end ;;
    description: "Percentile rank of user's 30-day rolling AI usage compared to all users on the same date"
  }

  dimension_group: time_to_merge {
    type: duration
    sql_start: ${first_commit_at_time} ;;
    sql_end: ${merged_at_time} ;;
    intervals: [hour, day]
    description: "Time difference between the first commit made on the pull request and the merge."
  }

  dimension: issue_number {
    type: string
    link: {
      label: "View Pull Request"
      url: "https://github.com/letsdeel/{{ repository_name }}/pull/{{ issue_number }}"
    }
  }

  dimension: target_branch_grouped {
    type: string
    label: "Target Branch Grouped"
    sql: case when ${base_ref} = 'dev' then 'Dev'
              when ${base_ref} = 'release-dev' then 'Release Dev'
              when ${base_ref} = 'master' then 'Master'
              else 'Other'
            end ;;
    description: "Target branch of the pull request"
  }

##################
#---- model MEASURES----#
##################

  measure: count_pull_requests {
    type: count
    description: "Total number of pull requests"
  }

  measure: count_merged_pull_requests {
    type: count
    filters: [is_merged: "Yes"]
    description: "Total number of merged pull requests"
  }

  # Statistics for Commits
  measure: total_commits {
    type: sum
    group_label: "Commits"
    sql: ${n_commits} ;;
    description: "Total number of commits across all pull requests"
  }

  measure: average_commits_per_pr {
    type: average
    group_label: "Commits"
    value_format_name: decimal_1
    sql: ${n_commits} ;;
    description: "Average number of commits per pull request"
  }

  measure: median_commits_per_pr {
    type: median
    group_label: "Commits"
    value_format_name: decimal_1
    sql: ${n_commits} ;;
    description: "Median number of commits per pull request"
  }

  measure: p95_commits_per_pr {
    type: percentile
    percentile: 95
    group_label: "Commits"
    value_format_name: decimal_1
    sql: ${n_commits} ;;
    description: "95th percentile number of commits per pull request"
  }

# Statistics for Authors
  measure: total_authors {
    type: sum
    group_label: "Authors"
    sql: ${n_authors} ;;
    description: "Total number of authors across all pull requests"
  }

  measure: average_authors_per_pr {
    type: average
    group_label: "Authors"
    value_format_name: decimal_1
    sql: ${n_authors} ;;
    description: "Average number of authors per pull request"
  }

  measure: median_authors_per_pr {
    type: median
    group_label: "Authors"
    value_format_name: decimal_1
    sql: ${n_authors} ;;
    description: "Median number of authors per pull request"
  }

  measure: p95_authors_per_pr {
    type: percentile
    percentile: 95
    group_label: "Authors"
    value_format_name: decimal_1
    sql: ${n_authors} ;;
    description: "95th percentile number of authors per pull request"
  }

  # Statistics for Lines Added
  measure: total_lines_added {
    type: sum
    group_label: "Lines Added"
    sql: ${lines_added} ;;
    description: "Total number of lines added across all pull requests"
  }

  measure: average_lines_added_per_pr {
    type: average
    group_label: "Lines Added"
    value_format_name: decimal_1
    sql: ${lines_added} ;;
    description: "Average number of lines added per pull request"
  }

  measure: median_lines_added_per_pr {
    type: median
    group_label: "Lines Added"
    value_format_name: decimal_1
    sql: ${lines_added} ;;
    description: "Median number of lines added per pull request"
  }

  measure: p95_lines_added_per_pr {
    type: percentile
    percentile: 95
    group_label: "Lines Added"
    value_format_name: decimal_1
    sql: ${lines_added} ;;
    description: "95th percentile number of lines added per pull request"
  }

  # Statistics for Lines Changed
  measure: total_lines_changed {
    type: sum
    group_label: "Lines Changed"
    sql: ${lines_changed} ;;
    description: "Total number of lines changed across all pull requests"
  }

  measure: average_lines_changed_per_pr {
    type: average
    group_label: "Lines Changed"
    value_format_name: decimal_1
    sql: ${lines_changed} ;;
    description: "Average number of lines changed per pull request"
  }

  measure: median_lines_changed_per_pr {
    type: median
    group_label: "Lines Changed"
    value_format_name: decimal_1
    sql: ${lines_changed} ;;
    description: "Median number of lines changed per pull request"
  }

  measure: p95_lines_changed_per_pr {
    type: percentile
    percentile: 95
    group_label: "Lines Changed"
    value_format_name: decimal_1
    sql: ${lines_changed} ;;
    description: "95th percentile number of lines changed per pull request"
  }

  # Statistics for Lines Deleted
  measure: total_lines_deleted {
    type: sum
    group_label: "Lines Deleted"
    sql: ${lines_deleted} ;;
    description: "Total number of lines deleted across all pull requests"
  }

  measure: average_lines_deleted_per_pr {
    type: average
    group_label: "Lines Deleted"
    value_format_name: decimal_1
    sql: ${lines_deleted} ;;
    description: "Average number of lines deleted per pull request"
  }

  measure: median_lines_deleted_per_pr {
    type: median
    group_label: "Lines Deleted"
    value_format_name: decimal_1
    sql: ${lines_deleted} ;;
    description: "Median number of lines deleted per pull request"
  }

  measure: p95_lines_deleted_per_pr {
    type: percentile
    percentile: 95
    group_label: "Lines Deleted"
    value_format_name: decimal_1
    sql: ${lines_deleted} ;;
    description: "95th percentile number of lines deleted per pull request"
  }

  # Time to merge
  measure: average_time_to_merge_hours {
    type: average
    group_label: "Time to merge"
    value_format_name: decimal_1
    sql: ${hours_time_to_merge} ;;
    description: "Average time in hours from first commit to merge"
  }

  measure: median_time_to_merge_hours {
    type: median
    group_label: "Time to merge"
    value_format_name: decimal_1
    sql: ${hours_time_to_merge} ;;
    description: "Median time in hours from first commit to merge"
  }

  measure: p95_time_to_merge_hours {
    type: percentile
    percentile: 95
    group_label: "Time to merge"
    value_format_name: decimal_1
    sql: ${hours_time_to_merge} ;;
    description: "95th percentile of hours from first commit to merge"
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
    group_label: "Authors"
    sql: ${author_user_id} ;;
    description: "Total number of unique authors"
  }

  # Statistics for Author Commits
  measure: total_author_commits {
    type: sum
    group_label: "Author Commits"
    sql: ${author_n_commits} ;;
    description: "Total number of commits by authors"
  }
  measure: average_author_commits {
    type: average
    group_label: "Author Commits"
    value_format_name: decimal_1
    sql: ${author_n_commits} ;;
    description: "Average number of commits per author"
  }

  measure: median_author_commits {
    type: median
    group_label: "Author Commits"
    value_format_name: decimal_1
    sql: ${author_n_commits} ;;
    description: "Median number of commits per author"
  }

  measure: p95_author_commits {
    type: percentile
    percentile: 95
    group_label: "Author Commits"
    value_format_name: decimal_1
    sql: ${author_n_commits} ;;
    description: "95th percentile number of commits per author"
  }

  # Statistics for Author Lines Added
  measure: total_author_lines_added {
    type: sum
    group_label: "Author Lines Added"
    sql: ${lines_added} ;;
    description: "Total number of lines added by authors"
  }

  measure: average_author_lines_added {
    type: average
    group_label: "Author Lines Added"
    value_format_name: decimal_1
    sql: ${lines_added} ;;
    description: "Average number of lines added per author"
  }

  measure: median_author_lines_added {
    type: median
    group_label: "Author Lines Added"
    value_format_name: decimal_1
    sql: ${lines_added} ;;
    description: "Median number of lines added per author"
  }

  measure: p95_author_lines_added {
    type: percentile
    percentile: 95
    group_label: "Author Lines Added"
    value_format_name: decimal_1
    sql: ${lines_added} ;;
    description: "95th percentile number of lines added per author"
  }


  # Statistics for Author Lines Changed
  measure: total_author_lines_changed {
    type: sum
    group_label: "Author Lines Changed"
    sql: ${lines_changed} ;;
    description: "Total number of lines changed by authors"
  }

  measure: average_author_lines_changed {
    type: average
    group_label: "Author Lines Changed"
    value_format_name: decimal_1
    sql: ${lines_changed} ;;
    description: "Average number of lines changed per author"
  }

  measure: median_author_lines_changed {
    type: median
    group_label: "Author Lines Changed"
    value_format_name: decimal_1
    sql: ${lines_changed} ;;
    description: "Median number of lines changed per author"
  }

  measure: p95_author_lines_changed {
    type: percentile
    percentile: 95
    group_label: "Author Lines Changed"
    value_format_name: decimal_1
    sql: ${lines_changed} ;;
    description: "95th percentile number of lines changed per author"
  }


  # Statistics for Author Lines Deleted
  measure: total_author_lines_deleted {
    type: sum
    group_label: "Author Lines Deleted"
    sql: ${lines_deleted} ;;
    description: "Total number of lines deleted by authors"
  }
  measure: average_author_lines_deleted {
    type: average
    group_label: "Author Lines Deleted"
    value_format_name: decimal_1
    sql: ${lines_deleted} ;;
    description: "Average number of lines deleted per author"
  }

  measure: median_author_lines_deleted {
    type: median
    group_label: "Author Lines Deleted"
    value_format_name: decimal_1
    sql: ${lines_deleted} ;;
    description: "Median number of lines deleted per author"
  }

  measure: p95_author_lines_deleted {
    type: percentile
    percentile: 95
    group_label: "Author Lines Deleted"
    value_format_name: decimal_1
    sql: ${lines_deleted} ;;
    description: "95th percentile number of lines deleted per author"
  }
}
