---

navigation:
  - title: Agent Handling Time
  - section: 1 - Introduction
  - section: 2 - Tables & Views
  - section: 3 - FAQs
  - section: 4 - Glossary
  - section: 5 - References
  - section: 6 - Contact Information
  - section: 7 - Feedback

---

<html>

<h1> <i><a href="https://deel.cloud.looker.com/explore/zendesk/agent_handling_time" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Agent Handling Time</a></i> - User Guide </h1>
<body>

<nav>
    <ul>
        <li><a href="#introduction">1 - Introduction</a></li>
        <li><a href="#explore-tables">2 - Tables & Views</a></li>
        <li><a href="#faqs">3 - Frequently Asked Questions (FAQs)</a></li>
        <li><a href="#glossary">4 - Glossary</a></li>
        <li><a href="#references">5 - References</a></li>
        <li><a href="#contact">6 - Contact Information</a></li>
        <li><a href="#feedback">7 - Feedback and Improvement</a></li>
    </ul>
</nav>



<h2 id="introduction">1 - Introduction:</h2>
<br><u><strong>Description:</strong></u> Model to monitor CX Agent Performance in Zendesk Tickets. Aggregates tickets interactions by Handling time.
<br><u><strong>Use Case:</strong></u> Track Agents Active time working on a Zendesk Ticket. The model calculates the time elapsed from when an agent is assigned to a ticket until the ticket's status is changed or the ticket is reassigned.
<br><u><strong>Business Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U01N0K075NH" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Yoav Lev Ran</a>
<br><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U029CCD9F0R" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Javier Gamboa</a>

<h2 id="explore-tables">2 - Tables & Views:</h2>
<p><H4><u><strong>Main Table:</strong></u> Agent Handling Time</H4>
<br><u><strong>Agent handling starts:</strong></u> Handling starts when either the agent is assigned to the ticket or the tickets' status is open & the agent was already assigned.
<br><u><strong>Agent handling ends:</strong></u> Handling ends when the tickets' status is updated or a new agent is assigned.
<br><u><strong>Handling Starting/Ending Event:</strong></u> Indicates the event(Status or Assignment) that initiated/ended the agent interaction at the moment of handling.
<br><u><strong>Filter to exclude OOO(Out of Office) interactions:</strong></u> Interactions where the ticket reopens and agent is OOO can be filtered out of the calculation or included based on the preference using the filter "Is Agent OOO?".
<br><u><strong>Filter for First ticket Handling:</strong></u> "Is First Handling?" can be used to get only the first interaction the ticket had.
</p>
<p><H4><u><strong>Joined Tables:</strong></u> Agent Details & Ticket Details</H4>
<br>Agent and ticket details are found in separate sections, including information like Team and POD.
</p>
<p><H4><u><strong>Relevant Metrics:</strong></u></H4>
<br><u><strong>Time to Handle:</strong></u>
<br>Calculates the time duration between:
<br>A) Moment an agent is assigned or the ticket reopens
<br>B) Until the ticket's status is changed or ticket is reassigned
<br><u><strong>Time to Response:</strong></u>
<br>Calculates the time duration between:
<br>A) Moment an agent is assigned to a ticket or the ticket reopens
<br>B) Until the agent responds publicly in the ticket
</p>


<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>
<p>- AHT calculates the time a ticket is in Open Status(except is reopened from 'Pending' status).</p>
<p>- Only statuses changes or reassignments are considered AHT Events.(These others are not considered: escalating/ side_conversations/applying a macro, etc.)</p>
<p>- AHT starts once the ticket is set to 'Open' status (except is coming from 'Pending') or a new agent is assigned.</p>
<p>- AHT ends if the status changes from 'Open' to any other status or a new agent is assigned.</p>
<p>- AHT ending event takes into account all statuses defined in Zendesk(pending included).</p>
<p>- Agents who are assigned to a ticket but do not participate in the conversation or do not change the status are still considered for the calculation.</p>
<p>- Cases where an agent is assigned, sends messages in the conversation, but does not change the status are also considered for the calculation.</p>
<p>- For the metric hygiene, agents need to mark every ticket interaction by updating the 'status'.</p>

<h2 id="glossary">4 - Glossary:</h2>
<p>AHT: Agent Handling Time</p>
<p>OOO: Out of Office</p>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_data_dictionary::data-dictionary/models/zendesk/explores/agent_handling_time" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Data Dictionary</a> - Only for Users with Explore Access</p>


<h2 id="references">5 - References:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Looker Diagram</a> - Only for Users with Explore Access </p>
<p> <a href="https://dbt-docs.deel.tools/index.html#!/overview" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16>dbt Docs</a> </p>


<h2 id="contact">6 - Contact Information:</h2>
<p> <a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>Data Team Service Desk</a> </p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<a href="https://letsdeel.slack.com/archives/C02TEJDKLD7" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#data-cx-sync</a>


</body>
</html>
