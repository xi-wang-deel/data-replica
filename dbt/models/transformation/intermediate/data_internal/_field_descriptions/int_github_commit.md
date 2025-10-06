# int_github_commit

{% docs int_github_commit__unique_key %}
Unique key combining commit sha and pull request, as same commit may appear on 
multiple pull requests
{% enddocs %}

{% docs int_github_commit__pull_request_creator_id %}
User id of the pull request creator
{% enddocs %}

{% docs int_github_commit__author_user_id %}
User id of the commit author
{% enddocs %}

{% docs int_github_commit__author_commit %}
A boolean flag indicating commit authored-and-committed by same user or via github ui
{% enddocs %}

{% docs int_github_commit__merge_onto_main_commit %}
A boolean flag indicating the commit is the pr merge result onto main/master
{% enddocs %}

{% docs int_github_commit__merge_commit %}
A boolean flag indicating any merge (pr merge or 2+ parent merge)
{% enddocs %}

{% docs int_github_commit__commit_jira_issue_key %}
parsed jira key from commit message when present (e.g., abc-123)
{% enddocs %}

{% docs int_github_commit__root_folder_list %}
array of top-level folders touched by the commit
{% enddocs %}

{% docs int_github_commit__edited_file_extension_list %}
array of file extensions edited by the commit
{% enddocs %}

{% docs int_github_commit__files_changed %}
number of files changed in the commit
{% enddocs %}

{% docs int_github_commit__tsx_files_changed %}
number of tsx files changed in the commit
{% enddocs %}

{% docs int_github_commit__js_files_changed %}
number of js files changed in the commit
{% enddocs %}

{% docs int_github_commit__ts_files_changed %}
number of ts files changed in the commit
{% enddocs %}

{% docs int_github_commit__json_files_changed %}
number of json files changed in the commit
{% enddocs %}

{% docs int_github_commit__sql_files_changed %}
number of sql files changed in the commit
{% enddocs %}

{% docs int_github_commit__md_files_changed %}
number of markdown files changed in the commit
{% enddocs %}

{% docs int_github_commit__lookml_files_changed %}
number of lookml files changed in the commit
{% enddocs %}

{% docs int_github_commit__lkml_files_changed %}
number of lkml files changed in the commit
{% enddocs %}

{% docs int_github_commit__jsx_files_changed %}
number of jsx files changed in the commit
{% enddocs %}

{% docs int_github_commit__py_files_changed %}
number of python files changed in the commit
{% enddocs %}

{% docs int_github_commit__yml_files_changed %}
number of yml files changed in the commit
{% enddocs %}

{% docs int_github_commit__yaml_files_changed %}
number of yaml files changed in the commit
{% enddocs %}

{% docs int_github_commit__html_files_changed %}
number of yaml files changed in the commit
{% enddocs %}

{% docs int_github_commit__css_files_changed %}
number of yaml files changed in the commit
{% enddocs %}

{% docs int_github_commit__tsx_lines_added %}
total tsx additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__js_lines_added %}
total js additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__ts_lines_added %}
total ts additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__json_lines_added %}
total json additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__sql_lines_added %}
total sql additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__md_lines_added %}
total markdown additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__lkml_lines_added %}
total lkml additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__lookml_lines_added %}
total lookml additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__jsx_lines_added %}
total jsx additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__py_lines_added %}
total python additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__yaml_lines_added %}
total yaml additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__yml_lines_added %}
total yml additions (lines added) in the commit
{% enddocs %}

{% docs int_github_commit__html_lines_added %}
total html additions (lines added) in the commit
{% enddocs %}


{% docs int_github_commit__css_lines_added %}
total css additions (lines added) in the commit
{% enddocs %}

