# Architecture decisions

**Project:** mini KYC proof of concept. A person enters an email and uploads an ID image. The system reads the name and document number, and stores them.

**Context:** one developer, 5 days, fictional data only.

**My priorities, in order:**

1. Remember the summary correctly.
2. Meet every requirement.
3. Finish in 5 days. Time limited.
4. Try to spend no money for this PoC.

---

## D1. Angular over React

**Status:** accepted

**Options considered:** Angular, React

**Decision:** Angular.

**My reason:** The app is one form with a file, one HTTP request and four states: idle, loading, result and error. Angular already includes forms, an HTTP client and dependency injection, so I do not spend time choosing libraries. I feel more comfortable with angular.

**What I give up:** A lighter first download. Angular also brings more structure than one screen needs.

**I would change it if:** the team already maintained React, or the form had to live inside another company's website.

**Advice received:** Claude first proposed React for its smaller setup, then agreed with Angular. I know it better, and its built-in forms and HTTP client cover the whole screen.

---

## D2. .NET 10 over Python

**Status:** accepted

**Options considered:** .NET 10 with controllers, .NET 10 with Minimal APIs, Python with FastAPI

**Decision:** .NET 10 Web API with controllers.

**My reason:** An external service reads the document, so my backend does not run any AI model. Its work is to validate the file, call the service, handle errors and store the result. ASP.NET Core covers that, and the compiler catches type errors early. Controllers also make it easy to show where HTTP ends and business rules begin. I am more familiar with .NET

**What I give up:** Python's AI libraries, and the shorter code of Minimal APIs.

**I would change it if:** I had to run my own OCR model. I would add a small Python service for that part and keep the API.

**Advice received:** Claude first proposed FastAPI for its shorter code, then agreed with .NET. I build and defend this project alone, so familiarity matters more.

---

## D3. Monolith with a separate core over microservices

**Status:** accepted

**Options considered:** everything in the controller, two projects, four projects (Clean Architecture), microservices

**Decision:** One API to deploy, split into two projects. `Kyc.Core` holds the business rules. `Kyc.Api` holds HTTP, Azure and MySQL.

**My reason:** I have one use case and one developer. Two projects let me test the rules without starting the API or calling Azure. More projects or services would add work without solving a problem I have. 

**What I give up:** I cannot scale or deploy each part separately.

**I would change it if:** reading documents used too much memory or slowed down the rest. I would move only that part to a worker with a queue.

**Advice received:** Claude first proposed one project with four parts, then agreed with two projects. With a separate `Kyc.Core`, the compiler keeps HTTP, Azure and MySQL out of the business rules.

---

## D4. MySQL over SQL Server

**Status:** accepted

**Options considered:** MySQL, SQL Server

**Decision:** MySQL.

**My reason:** SQL Server on Linux needs at least 2 GB of memory, and Railway's free trial gives up to 1 GB per service. MySQL fits, and Railway offers it ready to use. It has what I need: transactions, constraints, indexes and stored procedures. Im more familiar with MySQL.

**What I give up:** SQL Server features such as Always Encrypted, which hides sensitive columns even from the database administrator.

**I would change it if:** the bank already used SQL Server, or required that level of encryption.

**Advice received:** Claude also proposed MySQL. The 1 GB limit applies only to the Railway trial, and the Free plan gives 0.5 GB afterwards. I must test MySQL at that size if the demo has to outlive the trial.

---

## D5. Write only through a stored procedure

**Status:** accepted

**Options considered:** ADO.NET and Entity Framework Core for executing stored procedures.

**Decision:** The API saves each onboarding record by calling one stored procedure using ADO.NET and parameterized inputs. The procedure writes both tables (see D15) in one transaction.

**My reason:** The challenge requires a stored procedure. ADO.NET allows me to meet this requirement without introducing an unnecessary ORM. The database user will only have permission to execute the procedure, without direct access to the tables.

**What I give up:** SQL logic is harder to test than C#. For that reason, the procedure only stores data, and the business rules stay in `Kyc.Core`.

**I would change it if:** persistence or querying operations became complex enough to justify introducing an ORM.

**Advice received:** Claude agreed. It meets the requirement without an ORM, and a database user with only `EXECUTE` permission limits the damage if the API is compromised.

---

## D6. Azure Document Intelligence over Gemini Flash

**Status:** accepted, depends on a test with 5-10 fictional cards

**Options considered:** Azure Document Intelligence, Gemini Flash, AWS Rekognition, a free OCR library

**Decision:** Azure Document Intelligence, behind an interface called `IDocumentExtractor`.

**My reason:** Azure has a model made for identity documents. It returns the name and number in separate fields, each with a confidence score. I can use that score to reject a doubtful reading instead of storing a wrong value.

**What I give up:** Gemini is simpler to set up and adapts to any layout with one prompt. Also, Microsoft does not name Peru in its supported documents, so I must test it myself, but it works with spanish language.

**I would change it if:** the test failed, or Azure returned wrong data with high confidence. The interface lets me change the provider without touching the business rules.

**Advice received:** Claude also proposed Azure, with two checks. Test 5-10 fictional cards instead of three, including a blurry one, and use the results to set the rejection threshold. Confirm that the name and number return a confidence score, because Microsoft says not all fields do.

---

## D7. Official Azure library over direct HTTP calls

**Status:** accepted

**Options considered:** official Azure library, `HttpClient`, an AI framework

**Decision:** The official Azure library for .NET.

**My reason:** Azure does not answer at once: I send the image and then ask until the result is ready. The library already handles that wait, the retries and the typed fields. Writing it myself would be more code to test.

**What I give up:** One more dependency, with types that only exist in Azure. I keep them inside the class that implements `IDocumentExtractor`.

**I would change it if:** I moved to a provider that answers in a single, simple call.

**Advice received:** Claude had not covered this decision and agreed with it. The library handles the polling and retries, and its types should stay behind `IDocumentExtractor`.

---

## D8. Synchronous response over a queue

**Status:** accepted

**Options considered:** synchronous response, queue with workers

**Decision:** The person uploads the image and gets the result in the same request. If Azure takes too long, the API stops waiting and returns a 504 error.

**My reason:** Reading one document should take a few seconds, so the person can wait. One single path is easier to build, test and debug. A queue would add another service, a status for each job and repeated calls from the screen.

**What I give up:** If Azure fails or takes too long, the person has to try again. A queue could retry by itself.

**I would change it if:** Performance is affected.

**Advice received:** Claude agreed and recommended a timeout that returns 504, so a slow Azure response does not leave the person waiting.

---

## D9. Do not store the image

**Status:** accepted

**Options considered:** no storage, private file storage, image inside the database

**Decision:** I use the image to read the data and then discard it. I also delete the copy that Azure keeps. I only store the email, the extracted data and the timestamp.

**My reason:** The challenge does not ask me to keep the image. A photo of an ID can be used to impersonate someone, and nobody can steal from my system what I do not store. This is called data minimization.

**What I give up:** I cannot process the image again or review it later if there is a doubt.

**I would change it if:** a person had to review doubtful cases, or the law required keeping the image. I would store it encrypted, with limited access and a deletion date.

**Advice received:** Claude agreed and recommended deleting the copy in Azure after reading the result. Azure keeps the image for 24 hours by default, so discarding only my copy would be incomplete.

---

## D10. Show "Extraction completed" instead of "Verified"

**Status:** accepted

**Options considered:** "Verified" as in the mockup, "Number confirmed" with additional validation, and "Extraction completed" with reading confidence.

**Decision:** The screen displays "Extraction completed" alongside the extracted data and the OCR reading confidence.

**My reason:** Successfully extracting data from an identity document does not prove its authenticity or ownership. Displaying "Extraction completed" accurately represents what the system does without introducing unnecessary validation logic.

**What I give up:** The system does not independently validate the extracted document number or verify the document's authenticity. The challenge does not require these capabilities.

**I would change it if:** the project required document authenticity or identity verification beyond OCR-based data extraction.

**Advice received:** Claude proposed "Extracted" for the same reason, then preferred "Extraction completed" because it is clearer. Neither label claims that the identity was verified.

---

## D11. One standard error format

**Status:** accepted

**Options considered:** Problem Details (RFC 9457), my own format, status 200 with an error field

**Decision:** Every API error uses Problem Details, with the correct HTTP status code: 413 (file too large), 415 (file type not supported), 422 (invalid email or unreadable image), 429 (too many requests), 502 (Azure failed) and 504 (Azure took too long).

**My reason:** It is a standard and .NET already includes it. The frontend always reads the same fields, and the person gets a clear message, for example when the file type is not supported or the image is blurry. Returning 200 for an error would hide failures from logs and alerts.

**What I give up:** Some freedom, because I have to follow the structure of the standard.

**I would change it if:** the company already had its own error format.

**Advice received:** Claude first proposed a custom JSON format, then agreed with Problem Details because it is a standard already included in .NET. It also recommended the specific status codes.

---

## D12. Railway over AWS or Azure

**Status:** accepted

**Options considered:** Railway, Azure, AWS

**Decision:** Railway, with two services: one container that serves both the Angular website and the API, and one MySQL database.

**My reason:** I need everything online quickly and at no cost. Railway deploys it from GitHub in one project, with HTTPS and a private network. Serving the website and the API from the same address also avoids configuring CORS. In 5 days, my time is more limited than computing power.

**What I give up:** Railway has no region in South America, and it offers fewer services than AWS or Azure. The free trial ends after 30 days or 5 dollars of use.

**I would change it if:** the system handled real customer data or needed a service agreement. I would move to Azure or AWS, in a region closer to the users.

**Advice received:** Claude agreed with Railway but recommended one container for the website and the API instead of two services. Separate addresses are different origins, so the API would need CORS settings.

---

## D13. One repository with short branches

**Status:** accepted

**Options considered:** one repository, two repositories, GitFlow

**Decision:** One public repository for the frontend, the backend and the SQL. I use GitHub Flow: `main` is always ready to deploy, and each change has its own short branch.

**My reason:** I work alone and have one version online. I can change the API and the screen in the same pull request, and the committee only needs one link. GitFlow is useful for maintaining several versions, and I do not have that problem.

**What I give up:** Every change deploys both the website and the API, because they share one container.

**I would change it if:** different teams worked on each part and released at different times.

**Advice received:** Claude first proposed committing directly to `main`, then agreed with short branches. `main` deploys automatically, so branches keep unfinished work offline. Merge without squashing, because the challenge asks for a progressive commit history.

---

## D14. Rate limiting over a login

**Status:** accepted

**Options considered:** rate limiting only, a shared password with cookie authentication, and an identity provider.

**Decision:** The application has no login. The upload endpoint uses the rate limiter included in ASP.NET Core, with a limit per IP address.

**My reason:** The challenge asks for a publicly accessible application and does not require authentication. Rate limiting helps protect the Azure service quota without adding a login screen, cookies or an extra step for the committee.

**What I give up:** A determined visitor could still use up the 500 free Azure pages per month. The system also cannot identify individual users.

**I would change it if:** someone abused the quota, and I would then add a shared password. I would also change it if the application required user accounts, operator roles or auditability.

**Advice received:** I first proposed a shared password plus rate limiting. Claude recommended only rate limiting, because a login is not scored and adds a step for the committee. The password is worth adding only if losing the quota becomes a bigger risk than that extra step.

---

## D15. Two related tables over one

**Status:** accepted

**Options considered:** one table, two related tables

**Decision:** `customers` stores each email once. `onboarding_records` stores the name, document number, confidence and timestamp. One customer can have many onboarding records.

**My reason:** The same person can submit a document more than once, so the relationship is real. Two tables avoid repeating the email and meet the relational design requirement.

**What I give up:** Reading a full record needs a join. I also have no history of failed attempts, because I only store successful extractions. The database does not enforce one identity per customer: the same email can have records with different document numbers, and the same document number can appear under different emails.

**I would change it if:** the bank needed to audit failed attempts, or one onboarding needed several documents. I would also change it if the system verified who owns the document. I would then store the document number in `customers` with a unique constraint. The number alone would be enough, because this PoC only reads Peruvian DNIs.

**Advice received:** Claude recommended this model because my decisions did not cover it. The relational design is scored, and the data model is due on Day 2.

---

## D16. Reject files over 4 MB instead of resizing them

**Status:** accepted

**Options considered:** the 5 MB limit from the mockup, resizing large images, a 4 MB limit

**Decision:** The API accepts JPG and PNG files up to 4 MB. Larger files return a 413 error, and the screen shows the limit before the upload.

**My reason:** The free Azure tier accepts files up to 4 MB. A fixed limit is simple to validate and explain.

**What I give up:** Some phone photos are larger than 4 MB, so the person would have to choose a smaller image.

**I would change it if:** people often reached the limit, or I moved to the paid Azure tier, which accepts larger files.

**Advice received:** Claude first proposed resizing the image, then recommended the limit. Resizing in .NET would need an extra image library.

---

## D17. Docker and unit tests over the chatbot

**Status:** accepted

**Options considered:** all the bonus features, Docker and unit tests only, no bonus features

**Decision:** I include a `Dockerfile`, a `docker-compose.yml` and at least two unit tests for `Kyc.Core`. I do not build the RAG chatbot.

**My reason:** The deployment already needs a container, and `Kyc.Core` is easy to test alone. Both add value with little extra work.

**What I give up:** The bonus points for the chatbot.

**I would change it if:** every required item was finished before Day 5.

**Advice received:** Claude recommended this scope because the chatbot would take time from the scored requirements.

---
