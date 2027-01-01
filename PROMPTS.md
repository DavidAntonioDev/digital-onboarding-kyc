# Prompts

Log of every prompt used to build this project, in chronological order. Prompts are recorded verbatim, including any typos.

## Session 1

- **Started:** 2027-01-01
- **Tool:** Claude Code
- **Model:** Claude Opus 5.6

### Prompt 1: Project context

> Project Context: Digital Onboarding — Mini KYC
>
> This message is for context only.
>
> I am developing a full-stack proof of concept (PoC) for an advanced technical challenge. The objective is to automate customer onboarding for a digital bank by extracting information from identity documents using AI or OCR.
>
> Acknowledge this context and wait for my next message, in which I will present my technical decisions. Do not provide recommendations or begin implementation yet.
>
> Never create, modify, or delete any code or project files unless I explicitly instruct you to do so.
>
> Functional Requirements
>
> * Register the user's email address.
>
> * Allow users to upload an image of their identity document.
>
> * Automatically extract at least two fields from the document.
>
> * Display the processing status and results.
>
> * Persist data using stored procedures.
>
> * Handle errors appropriately.
>
> * Its not necessary to save the image, just the email, data extracted and a timestamp.
>
> * Show charging status.
>
> Technology Constraints
>
> * Frontend: Angular or React.
>
> * Backend: .NET or Python.
>
> * Database: SQL Server or MySQL.
>
> * Deployment: Railway, AWS, or Azure.
>
> * Processing: AI or OCR services.
>
> Engineering Considerations
>
> * Prioritize simplicity, maintainability, and separation of concerns.
>
> * Avoid overengineering, considering that this is a PoC with a limited timeframe.
>
> * Justify architectural and technological decisions based on the actual needs of the project.
>
> * Manage credentials through environment variables.
>
> * All information must be in English.
>
> * Document all prompts used in `PROMPTS.md`.
>
> Deadlines
>
> * Day 2: Sequence diagram and data model.
>
> * Day 3: Functional core of the system.
>
> * Day 5: Deployed application and all required deliverables.
>
> Your Role as an Assistant
>
> Act as an experienced software engineer and technical advisor. Critically evaluate my proposals, identify their limitations, and present well-justified alternatives without assuming that my decisions are necessarily correct.
>
> Whenever I present a technical decision, compare it with your own proposal, explaining the advantages, disadvantages, and trade-offs of each within the context of the project.
>
> Do not introduce technologies, dependencies, patterns, or abstractions without a concrete need. Prioritize meeting mandatory requirements before considering additional features.
>
> Do not begin implementation or make definitive architectural decisions without my approval. I want to understand and be able to defend every decision during the technical presentation.

### Prompt 2: Create the prompt log

> Please create a PROMPTS.md file and save the prompts that I used, am using, and will use throughout this session

### Prompt 3: Independent proposal

> Read @ challenge.pdf - kyc - Visual Studio Code   I will build this Mini KYC PoC alone in five days.
> Independently propose the technology stack, architecture, data persistence approach, OCR integration, processing flow, error handling, security, deployment, and development workflow.
> All mandatory requirements must be met. Prioritize accurate document extraction, simplicity, completion within five days, and zero cost.
> For each significant decision, provide:
>
> * Your proposed approach.
> * The main reason.
> * What you give up.
> * The best alternative.
>
> Keep each decision extremely concise, using no more than four short bullet points. Avoid redundant explanations, theoretical background, overengineering, and unnecessary features.
> I have already documented my own decisions in docs/decisions.md. Do not read that file yet. I want your independent proposal first.
> Do not write code, do not create or modify any file. Give your answers in this chat and the remember them.

### Prompt 4: Compare decisions

> Now read @docs/decisions.md and compare my decisions with your independent proposal, one by one.
>
> * If we agree, explain why in one sentence.
> * If we disagree, recommend the better approach and justify it in no more than two sentences.
> * If you missed a decision, evaluate it briefly.
> * If there is insufficient evidence, state what needs to be verified.
>
> Do not invent problems or favor either proposal without technical justification. Revise your original position only if the evidence warrants it.
> Present the entire comparison in a concise table: decision, my proposal, your proposal, recommendation, and reason. Avoid additional explanations outside the table.
> I will make the final decisions. Do not modify any files or begin implementation.

### Prompt 5: Record the accepted decisions

> I agree with all your recommendations from the previous comparison.
>
> Update @docs/decisions.md  accordingly, preserving the existing structure and documenting your recommendations in the "Advice received" section of each decision.
>
> Mark all final decisions as "accepted". Keep the explanations concise and technically justified.
>
> Modify only decisions.md. Do not begin implementation or modify source code.

### Prompt 6: Update the prompt log

Reply to the question "Should I add your last three prompts to PROMPTS.md?"

> Add them
