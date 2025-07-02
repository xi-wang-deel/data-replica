# stg_github_deel__github_commit


{% docs stg_github_deel__github_commit__commit_sha %}
The SHA hash that uniquely identifies the Git commit. This field serves as the primary key for the commit.
{% enddocs %}

{% docs stg_github_deel__github_commit__repository_id %}
The internal ID of the GitHub repository where the commit was made.
{% enddocs %}

{% docs stg_github_deel__github_commit__author_email %}
Email address of the person who originally wrote the code.
{% enddocs %}

{% docs stg_github_deel__github_commit__author_name %}
Name of the person who originally authored the code.
{% enddocs %}

{% docs stg_github_deel__github_commit__committer_email %}
Email address of the person who committed the code to the repository.
This may differ from the author if the commit was made on behalf of someone else.
{% enddocs %}

{% docs stg_github_deel__github_commit__committer_name %}
Name of the person who committed the code to the repository.
{% enddocs %}

{% docs stg_github_deel__github_commit__message %}
The commit message written by the author or committer, describing the changes made.
{% enddocs %}

{% docs stg_github_deel__github_commit__committer_date %}
Timestamp of when the commit was added to the repository.
{% enddocs %}

{% docs stg_github_deel__github_commit__author_date %}
Timestamp of when the original author created the changes in the commit.
{% enddocs %}

{% docs stg_github_deel__github_commit___fivetran_synced %}
Timestamp when the commit record was last synced into the warehouse by Fivetran.
{% enddocs %}