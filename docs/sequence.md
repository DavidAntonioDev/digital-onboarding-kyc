# Sequence of one onboarding

- Solid arrows are calls and dashed arrows are answers. Codes such as D9 point to [decisions.md](decisions.md).
- Arrows show what happens at runtime, not project dependencies: in the code, only `Kyc.Api` references `Kyc.Core` (D3).
- Errors from Azure and MySQL pass back through `Kyc.Core` before `Kyc.Api` answers. The diagram skips that step.
- The confidence threshold comes from the test with fictional cards (D6).
- The size limit has two checks with the same 413 answer (D16). The middleware rejects a request that declares more than 5 MB before reading it, and the controller checks that the file is at most 4 MB.
- To confirm in the test with fictional cards (D6): that Azure accepts the deletion while the analysis is still running. If it does not, or if Azure never gave an ID, the copy stays in Azure for about 24 hours (D9).
- Not in decisions.md: 10 requests per minute, the 5 MB request limit, 20 seconds, the limited deletion wait, the lowest confidence rule, the length check, 422 for a missing image or score, both 500 errors, the message when there is no answer, and the returned record ID.

```mermaid
sequenceDiagram
    autonumber
    actor Person
    participant Web as Web page (Angular)
    box transparent One deployed API (D3)
        participant Api as Kyc.Api
        participant Core as Kyc.Core
    end
    participant Azure as Azure Document Intelligence
    participant DB as MySQL

    Note over Person,DB: General rules, valid at every step<br/>Every error from Kyc.Api is Problem Details and carries the message that the person reads (D11)<br/>Unexpected error inside the API: 500 Problem Details, the person reads "Something went wrong. Please try again later." (D11)<br/>No answer, or an error without Problem Details: the page stops loading, the person reads "Could not reach the service. Please try again later." (D1, D11)<br/>Kyc.Api discards its own image when processing finishes and also when it fails (D9)

    Note over Person,Web: The page shows the 4 MB limit before the upload (D16)
    Person->>Web: Write email, choose image, press the button
    Web->>Web: Show loading (D1)
    Web->>Api: Email and image in one multipart/form-data request

    Note over Web,Api: Kyc.Api checks in this order<br/>and stops at the first failure
    break More than 10 requests per minute from one IP (D14)
        Api-->>Web: 429 Problem Details
        Web-->>Person: "Too many requests. Wait a minute and try again."
    end
    break File larger than 4 MB (D16)
        Api-->>Web: 413 Problem Details
        Web-->>Person: "The image exceeds 4 MB. Choose a smaller file."
    end
    break Email not valid (D11)
        Api-->>Web: 422 Problem Details
        Web-->>Person: "Write a valid email, for example name@example.com."
    end
    break No image in the request
        Api-->>Web: 422 Problem Details
        Web-->>Person: "Choose a JPG or PNG image of your document."
    end
    break File not JPG or PNG (D16)
        Api-->>Web: 415 Problem Details
        Web-->>Person: "Unsupported file type. Choose a JPG or PNG image."
    end

    Api->>Core: Email and checked image
    Core->>Api: Extract the document, through an interface (D3, D6)
    Api->>Azure: Analyze the image, SDK polls and retries (D7)
    Azure-->>Api: Result or error, if it arrives within 20 seconds (D8)
    opt Azure gave an ID for the analysis, also after a failure or timeout
        Api->>Azure: Request deletion of the copy, one attempt (D9)
        Note over Api,Azure: The wait for this request is limited, so cleanup failure does not prevent<br/>the API from returning its original response. Only a warning is logged (D9)
    end
    break Azure rejects the image as corrupted or unreadable (D6)
        Api-->>Web: 422 Problem Details
        Web-->>Person: "Could not read the document. Upload a clearer image."
    end
    break Azure fails for a reason unrelated to the image (D11)
        Api-->>Web: 502 Problem Details
        Web-->>Person: "Document processing failed. Please try again later."
    end
    break Azure takes longer than 20 seconds (D8)
        Api-->>Web: 504 Problem Details
        Web-->>Person: "Processing took too long. Please try again."
    end
    Api-->>Core: First name, last name and document number, with the available confidence scores

    break Any of the three fields missing, unscored, below the threshold or too long (D6)
        Core-->>Api: Reading rejected
        Api-->>Web: 422 Problem Details
        Web-->>Person: "Could not read the document. Upload a clearer image."
    end
    Core->>Core: Accept and keep the lowest field confidence

    Core->>Api: Save the onboarding, through an interface (D3)
    Api->>DB: Call one stored procedure (D5)
    Note over DB: One transaction (D5, D15):<br/>reuse or create the customer,<br/>then insert the onboarding record
    break MySQL cannot save
        Api-->>Web: 500 Problem Details
        Web-->>Person: "Could not save the record. Please try again later."
    end
    DB-->>Api: ID and timestamp of the new onboarding record (D15)
    Api-->>Core: ID and timestamp
    Core-->>Api: Saved onboarding data
    Api-->>Web: 201 Created with the saved onboarding data
    Web-->>Person: "Extraction completed", data and confidence (D10)
```
