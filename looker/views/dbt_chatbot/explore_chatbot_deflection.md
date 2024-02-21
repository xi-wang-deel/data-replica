---

navigation:
  - title: Chatbot Deflection
  - section: 1 - Introduction
  - section: 2 - Tables & Views
  - section: 3 - FAQs
  - section: 4 - Glossary
  - section: 5 - References
  - section: 6 - Contact Information
  - section: 7 - Feedback

---

<html>

<h1> <i><a href="https://deel.cloud.looker.com/explore/chatbot/chatbot_deflection" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Chatbot Deflection</a></i> - User Guide </h1>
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
<br><u><strong>Description:</strong></u> Model to monitor Chatbot Provider Performance in Zendesk Tickets.
<br><u><strong>Use Case:</strong></u> Track if the chatbot handles and resolves customer inquiries without the need for human intervention(CX Agent).When a customer interacts with a chatbot and receives a satisfactory resolution to their issue, it is considered a deflection because the chatbot has successfully diverted or "deflected" the inquiry away from a human customer support agent. This helps reduce the workload on human agents by handling routine or simple inquiries, allowing them to focus on more complex issues.
<br><u><strong>Business Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U03F89L5QHK" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Nosazena Oghoanina</a>
<br><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U029CCD9F0R" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Javier Gamboa</a>

<h2 id="explore-tables">2 - Tables & Views:</h2>
<p><H4><u><strong>Main Table:</strong></u> Chatbot Deflection</H4>

</p>
<p><H4><u><strong>Relevant Metrics:</strong></u></H4>
<br><u><strong>Session Neglected:</strong></u> Sessions where the chat is abandoned at the point of being shown a drop down selection - lastWorkflowName not contains '__' and lastWorkflowName is not in ('Greeting', 'Salutations', 'KB Lookup', 'Need detail', 'Unknown Question', 'Contact Agent', 'Phone Support', 'Positive review', 'SVB', 'Visit help center', 'Negative review', 'Empty', 'CSAT Test (CX)'))
<br><u><strong>Session Not Started:</strong></u> Sessions where the chat is abandoned and lastWorkflowname is in ('Greetings', 'Salutations')
<br><u><strong>Session Unmatched:</strong></u> Sessions where the chatbot fails to recognise or match the query - lastWorkflowName inn ('KB Lookup', 'Need detail', 'Unknown Question') or in ('Contact Agent', 'Phone Support') and lastRootcauseName is null
<br><u><strong>Session Contact an Agent:</strong></u> Sessions where lastWorkflowName in ('Contact Agent', 'Phone Support') and lastRootcauseName is not null or astWorkflowName in ('Negative Review')
<br><u><strong>Session Empty:</strong></u> Sessions where lastWorkflowName = 'Empty'
<br><u><strong>Session Test:</strong></u> Sessions where lastWorkflowName = 'CSAT Test (CX)'
<br><u><strong>Deel Self Served:</strong></u> Sessions deflected where lastWorkflowName contains '__' OR lastWorkflowName in ('Positive review', 'SVB', 'Visit help center')
<br><u><strong>Session Undefined - Other:</strong></u> Sessions that dont fall under any other Category.
<br><u><strong>Effective Self-Served:</strong></u> Deel Self Served Count/ (Contact an Agent Count + Deel Self-Served Count)


<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>
<p>-<u><strong> Root Cause:</strong></u> Coming from Cohere or Zendesk Ticket inserted in Heap event</p>
<p>-<u><strong> Domain:</strong></u> Comes from Root Cause Master List Mapping provided by CX</p>
<p>- <u><strong>Pod:</strong></u> Depends on the agent POD (Agent registered in the Heap Event)</p>
<p>-<u><strong> Self Served:</strong></u> Sessions that didnt have a Handover/Survey/Zendesk Ticket Created/Agent Assigned -- Not Started sessions are discarded -- If a chat is self served, and the same user returns within the next hour and escalates to a human (so the subsequent chat is not self served), the original chat is excluded.</p>

<h2 id="glossary">4 - Glossary:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_data_dictionary::data-dictionary/models/zendesk/explores/agent_handling_time" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Data Dictionary</a> - Only for Users with Explore Access</p>


<h2 id="references">5 - References:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Looker Diagram</a> - Only for Users with Explore Access </p>
<p> <a href="https://dbt-docs.srd.deel.tools/#!/overview" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16>dbt Docs</a> </p>


<h2 id="contact">6 - Contact Information:</h2>
<p> <a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>Data Team Service Desk</a> </p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<a href="https://letsdeel.slack.com/archives/C02TEJDKLD7" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#data-cx-sync</a>
