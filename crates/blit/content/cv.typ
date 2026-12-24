#import "../templates/cv.typ": cv, job, project, small, stars-of

#let daily = (
  "TypeScript",
  "Elixir",
  "GraphQL",
  "Node.js",
  "PostgreSQL",
  "React",
  "Next.js",
  "Docker",
  "Git",
  "GitHub Actions",
  "Tailwind",
  "CSS",
  "bash/zsh",
  "Linux",
  "Pulumi",
  "Vite",
  "Zustand",
  "agentic AI tooling and MCPs",
)
#let strong-skills = (
  "Go",
  "Python",
  "React Native",
  "gRPC and Protobuf",
  "Kubernetes",
  "Astro",
  "Terraform",
  "AWS (CDK, Lambda, API Gateway, DynamoDB, S3, CloudFront, Cognito, ECS/Fargate, RDS, IAM, Route53, SQS, SES, CloudWatch)",
  "Redis",
  "Memcached",
  "Zod",
  "esbuild",
  "bun",
  "MobX-State-Tree",
  "Redux",
  "RxJS",
  "WebSockets",
  "Kafka",
  "i18n",
  "TDD/BDD",
)
#let worked-with = (
  "Rust",
  "NestJS",
  "Express",
  "Swift",
  "Java",
  "Kotlin",
  "Django",
  "Flask",
  "Celery",
  "Cython",
  "Twisted",
  "MySQL",
  "MSSQL",
  "MongoDB",
  "CouchDB",
  "Couchbase",
  "ArgoCD",
  "Ansible",
  "Azure and Azure Policy",
  "Concourse",
  "CircleCI",
  "BitBucket Pipelines",
  "GitLab CI",
  "Traefik",
  "Nginx",
  "Apache",
  "ZeroMQ",
  "Socket.IO",
  "C#",
  ".NET",
  "C++",
  "C",
  "x86 assembly",
  "Qt",
  "PHP",
  "AngularJS",
  "jQuery",
  "SASS/LESS",
  "Cloud Foundry",
  "BOSH",
  "Mesos/Marathon",
  "unikernels",
)

#show: cv.with(
  name: "James Cleveland",
  role: "senior full stack engineer",
  email: "jc@blit.cc",
  github: "radiosilence",
  portfolio: "radiosilence.dev",
  location: [London or remote. I like working with people in person, as long as there's some
    flexibility.],
  keywords: daily + strong-skills,
)

Polyglot engineer. Twenty-five years writing code, twenty paid for, spanning frontend,
backend, infrastructure, mobile and embedded. Elixir and Go services, GraphQL gateways, React,
native Swift and Kotlin, Rust tooling, and Kubernetes declared in Terraform and Pulumi. I care more
about how a system is architected and that the language choice is appropriate, than having any
specific preference.

I like greenfield, and I like taking something that works and making it what it should have been. I
started out freelancing, so I'm used to owning every bug and making the product and UX decisions.
Explaining my thinking is part of the job. If I can't get an idea across, I don't understand it well
enough yet, and explaining it clearly is how I get the best ideas out of other people, often better
than mine.

I grew up believing technology would free people, and that's something that takes continuous work -
you can build something amazing that allows you to operate without renting everything, but unless
it's intuitive and accessible, it will fail to emancipate them.

My recent projects are AI-assisted. Without experience, these tools make it easy to stop learning;
with it, you know which questions to ask in order to get things built quickly and without a loss of
quality. I think the key is to become as exceptional at using AI to
solve problems, as we were with characters on a screen and our raw brains, but retain the
love and curiosity for the low-level mechanisms that underpin it all.

I'm the person people come to when something needs doing properly and with love.

= Selected Work

- *#link(<fresha>)[Moved Fresha's reviews out of the monolith]* with the marketplace live the whole
  time, so 90M rows had to go across without any downtime. The Elixir service I designed for it now
  serves 157M requests a week.
- *#link(<engineerbetter>)[Convinced Microsoft to change Azure Policy.]* Credit Suisse needed a
  compliance check it couldn't do yet, so I went and made the case in person, and a few weeks later
  everyone on Azure had it.
- *#link(<contributed>)[I'm the original reason pip validates HTTPS certificates.]* I wrote the patch
  for it in 2013, which shipped in pip 1.3 as the fix for CVE-2013-1629, and they thanked me in the
  release notes.
- *Built #link("https://koan.rocks")[kōan]*, my dream music player, after 25 years of messing about
  with music and being annoyed with pretty much everything else. It has native apps for macOS, Linux,
  iOS, Android and Apple TV, and a server so you can take your own collection with you.

= Recent Work

#job(
  role: [Senior Full Stack Engineer],
  org: link("https://fresha.com")[Fresha],
  from: 2025,
  to: none,
  label: <fresha>,
  about: [World's largest beauty & wellness marketplace: 1 billion+ appointments, 120k+ partner
    businesses across 120+ countries],
  skills: (
    "Elixir",
    "Phoenix",
    "Ecto",
    "OTP",
    "gRPC",
    "GraphQL",
    "TypeScript",
    "Next.js",
    "React",
    "PostgreSQL",
    "Kafka",
    "Snowflake",
    "Datadog",
    "Kubernetes",
  ),
)[
  - *Took reviews out of the monolith and into their own service*, which I designed and led. Ratings
    decide where a venue ranks, so this is some of the most important data in the company, and I had
    to agree the new boundary with the ten teams who depended on it. It's Elixir with its own
    Postgres, denormalised so that aggregates, facets and sorting never have to join across domains.
    Other services talk to it over gRPC, the apps use GraphQL with cost limits and field-level
    redaction, and an outbox sends changes to Kafka for the marketplace ranking. I wrote a migration
    tool that picks up where it left off and slows down when the database is struggling, and we
    moved 90M rows with no downtime and every stage reversible. I owned delivery across web, iOS,
    Android and backend, and we took reads from a 5% canary to 100% in two days (with me on the
    pager). It now serves 157M requests a week.
  - *Rebuilt consumer search* across the web app, the gateway and the search service, including
    autocomplete, search history as its own service, and map clustering on the server that streams
    in as you pan around. The new one gets around 119M requests a week, and I got to delete the old
    one.
  - *Built AI review replies*, a paid feature that writes replies in the business's own voice. I did
    the whole thing, from generation and moderation through to scheduled publishing, billing and the
    UI.
  - *Shipped Loyalty*, my first project and Fresha's largest consumer release at the time. I worked
    on points, tiers and the wallet, from schema to UI, and learned Elixir along the way.
  - *Contributed a lot to how the organisation thinks about supply chain attacks*, and how to reduce
    the threat of them. I've also hardened the shared Elixir libraries, mentored other engineers,
    and built an internal Claude plugin marketplace, including a skill that takes a ticket all the
    way to an open pull request.
]

#job(
  role: [Senior Full Stack Engineer],
  org: link("https://apolitical.co")[Apolitical],
  from: 2024,
  skills: (
    "Next.js",
    "NestJS",
    "React",
    "TypeScript",
    "Kubernetes",
    "Vite",
    "Express",
    "SCSS",
    "GitHub Actions",
  ),
)[
  - Built new features in Next.js and APIs in NestJS for their new architecture, whilst keeping the
    existing React frontends and Express microservices running until the move was done.
  - Tracked down performance problems in services on Kubernetes, and extended the GitHub Actions
    pipelines.
]

#job(
  role: [Senior Cloud Native Engineer],
  org: link("https://container-solutions.com")[EngineerBetter],
  from: 2022,
  to: 2024,
  label: <engineerbetter>,
  skills: (
    "AWS",
    "Azure",
    "Kubernetes",
    "Terraform",
    "Concourse",
    "Docker",
    "Go",
    "Python",
    "CSPM",
    "Cloud Foundry",
    "BOSH",
  ),
)[
  - Joined a small, elite consultancy to broaden my skills beyond frontend, helping companies move
    over to continuous deployment and the cloud. We made hugely complex enterprise projects more
    manageable, declarative and reproducible, eschewing strict GitOps where it got in the way of
    resilience to drift.
  - Wrote Kubernetes controllers in Go, and a lot of CI in Concourse, GitHub Actions and GitLab (at
    that scale it's a complex system of its own).
  - Implemented Cloud Security Posture Management for several clients, which in Credit Suisse's case
    meant visiting the Microsoft office in Paddington in order to (successfully) convince them to
    add a check that Azure Policy couldn't do yet.
  - Wrote Python tooling to audit code and deployments across estates too large to go through by
    hand.
  - Contributed to Kubernetes External Secrets Operator between clients, mostly by pairing with less
    experienced engineers and helping them find their feet.
]

#job(
  role: [Consultant Full Stack / Mobile Engineer],
  org: [#link("https://superbikefactory.co.uk/")[Superbike Factory] (Freelance)],
  from: 2021,
  to: 2024,
  note: [Concurrent with EngineerBetter, ROXi and Sapien Interactive],
  skills: (
    "React Native",
    "Expo",
    "TypeScript",
    "AWS CDK",
    "Lambda",
    "DynamoDB",
    "API Gateway",
    "CloudFront",
    "MobX-State-Tree",
    "BitBucket Pipelines",
  ),
)[
  - Built an internal Android app for bike delivery drivers to see their jobs, upload notes and
    photos, do their training (videos and quizzes), and pay the customer. An old manager needed it
    quickly and for a reasonable cost, and I was the only person he trusted to get it done (and done
    well).
  - Had free rein over the entire app and infrastructure, which was nice. I opted for React Native
    on Expo, with CDK, Lambda, DynamoDB, API Gateway and CloudFront for the backend, as his existing
    services were already on AWS.
  - Audited their existing infrastructure too, and fixed a bunch of security holes for them.
]

#job(
  role: [Lead Developer],
  org: link("https://roxi.tv")[ROXi],
  from: 2020,
  to: 2022,
  skills: (
    "Swift",
    "Java",
    "WebSockets",
    "React Native",
    "TypeScript",
    "Astro",
    "React",
    "Node.js",
    "AWS",
    "MobX-State-Tree",
    "Vite",
  ),
)[
  - Came up with the idea of running a WebSocket server on the phone for the core product, a React
    Native companion to their TV app. The TV side had to run in a browser and couldn't host one
    itself, and this let the two talk directly over the LAN with low latency.
  - Implemented it with native modules in Java and Swift, and had to do some work to make them
    thread safe on iOS (using Grand Central Dispatch).
  - Built several other projects from scratch, the main ones being some internal curation tools
    using MobX-State-Tree and Vite, and a statically generated e-commerce and account site in Astro,
    which was very new at the time.
]

#job(
  role: [Consultant Frontend Developer],
  org: [#link("https://bootbag.co")[Sapien Interactive] (Freelance)],
  from: 2019,
  to: 2024,
  note: [Concurrent with ROXi, EngineerBetter and Superbike Factory],
  skills: ("React Native", "TypeScript", "Firebase", "MobX-State-Tree", "Node.js", "WebSockets"),
)[
  - Built the app for a very new startup (and a reboot of an earlier project I'd worked on) using
    React Native, MobX-State-Tree and Firebase, after being recruited by an old business partner.
  - Refactored the codebase away from class components and into hooks. I was sceptical of MobX at
    first, as I preferred the explicit, functional immutability of Redux, but I approached it with
    an open mind, and the simplicity and elegance of it were worth it.
]

#job(
  role: [Senior Mobile Developer],
  org: link("https://zopa.com")[Zopa Financial Services],
  from: 2018,
  to: 2020,
  skills: ("Swift", "Kotlin", "React Native", "TypeScript", "Redux", "Java", "Kafka", "detox"),
)[
  - Jumped into the world of fintech, leading development of the credit card part of Zopa's app in
    React Native and Redux. I was lucky enough that the developers there were into keeping the
    codebase modern, well reviewed and well tested.
  - Wrote native modules in Swift and Kotlin for Stripe's card issuing API. It was so new that the
    documentation wasn't complete yet, so I had to translate Objective-C into Swift despite knowing
    neither language (and it worked).
  - Had a strong connection to the analysts and backend developers, contributing the odd backend
    fix, and learned the financial products in depth in order to be more effective as an engineer.
]

= Open Source

The newer projects here are AI-assisted, which lets me be more of an architect, technical lead and
product owner than the person typing out the code. The older ones are from before that was possible.
It's all open source, so have a look around.

== Created

- #project(name: "nano-web", url: "https://github.com/radiosilence/nano-web", lang: "Rust", stars: 240)[
    a static file server, originally in Go and rebuilt in Rust, that pre-computes and pre-compresses
    every possible response ahead of time, so that serving one is just feeding the kernel a buffer.
    It's what serves this site.]
- #project(name: "jaritanet", url: "https://github.com/radiosilence/jaritanet", lang: "TypeScript")[
    production-grade declarative infrastructure for my homelab, as a single Pulumi stack. It creates a
    VPS, installs k3s on it, and deploys everything into the cluster it just built, with changes
    previewed on the pull request and applied on merge. Personally not a big Helm fan, as Pulumi's
    type safety is much nicer.]
- #project(
    name: "kōan",
    url: "https://koan.rocks",
    lang: "Rust/Swift/Kotlin",
    source: "https://github.com/radiosilence/koan",
  )[a music player and server for your own collection, and you don't have to be technical to use it.
    You share your library from your computer, scan a QR code, and it's on your phone. It has EQ and room
    correction for each output, DLNA, and playback you can move between devices (à la AirPlay), all on
    one Rust core, and it stays compatible with OpenSubsonic so that everyone plays nicely together.]
- #project(
    name: "dïther",
    url: "https://radiosilence.dev/work/dither",
    lang: "Rust",
    source: "https://github.com/radiosilence/dither",
  )[an image and video hosting service and app designed for minimalism, viewing experience and image
    quality, with no ads and no cruft. Everything you share is stripped of its metadata, so a link
    never gives away where you were or what camera you used.]
- #project(
    name: "GrogLog",
    url: "https://groglog.io",
    lang: "Rust/Swift/Kotlin",
    source: "https://github.com/radiosilence/groglog",
  )[a free drink tracker for people who want to cut down. I hate the concept of people profiting off
    others' struggles, so I set out to build something easily better than the paid alternatives, with
    no account, adverts or server. It plans a gradual reduction within UK clinical guidance, and shows
    your sleep and heart rate against the night before.]
- *MCP servers in Rust*: #link("https://github.com/radiosilence/fastmail-cli")[fastmail-cli]
  #small(stars-of(85)) (which predates Fastmail's official one, and goes a lot further with mail),
  #link("https://github.com/radiosilence/tfl-mcp")[tfl-mcp],
  #link("https://github.com/radiosilence/caldav-cli")[caldav-cli] and
  #link("https://github.com/radiosilence/mainlynorfolk-mcp")[mainlynorfolk-mcp]. Every tool an MCP
  server exposes costs context whether it's used or not, so these all share a design of mine with just
  two, one to read a GraphQL schema and one to query it. A model can ask for exactly the fields it
  needs, which uses far fewer tokens, and can read why a query failed.
  #link("https://github.com/radiosilence/mcp-gateway")[mcp-gateway] handles the OAuth flow,
  and stores each user's secrets and injects them into headers for the MCP servers to wear, so they work
  as connectors in Claude.
- #project(name: "watchwoman", url: "https://github.com/radiosilence/watchwoman", lang: "Rust")[
    a drop-in watchman replacement that doesn't eat your RAM.]
- #project(name: "blit.cc", url: "https://github.com/radiosilence/blit", lang: "Rust")[this site, in 36
    locales. It's a Rust server that's crawled into static files, so all the browser gets is HTML,
    CSS and a font, and the CV's page and its PDF are typeset from the same file. The tooling I wrote for
    it has since become its own projects, #link("https://github.com/radiosilence/sando")[sandō] and
    #link("https://github.com/radiosilence/askama-gettext")[askama-gettext].]
- *Earlier*: #link("https://github.com/radiosilence/xr")[xr] #small(stars-of(440)), a tiny XMLHttpRequest
  wrapper from before `fetch`, and #link("https://github.com/radiosilence/Ham")[Ham] #small(stars-of(380)), a
  PHP microframework from when that was a reasonable thing to write.

== Contributed <contributed>

- *#link("https://github.com/pypa/pip")[pip]*: my original pull request for SSL certificate
  verification, #link("https://github.com/pypa/pip/pull/789")[\#789], was carried into
  #link("https://github.com/pypa/pip/pull/791")[\#791] and shipped in pip 1.3 as the fix for
  CVE-2013-1629.
- *Elsewhere*: a static prerendering fix in #link("https://github.com/TanStack/router")[TanStack Router],
  timedelta support in the JSON encoder of
  #link("https://github.com/encode/django-rest-framework")[Django REST Framework], compact and percent
  number formatting for Elixir in #link("https://github.com/hansihe/icu_ex")[icu_ex], taking the Go
  version from `go.mod` in Cloud Foundry's
  #link("https://github.com/cloudfoundry/go-buildpack")[go-buildpack], and unikernel packaging fixes in
  #link("https://github.com/nanovms/ops")[ops], plus bits and pieces in
  #link("https://github.com/tummychow/git-absorb")[git-absorb],
  #link("https://github.com/react-native-webview/react-native-webview")[react-native-webview],
  #link("https://github.com/jazzband/sorl-thumbnail")[sorl-thumbnail] and
  #link("https://github.com/bowser-js/bowser")[bowser].

= Skills

AI is changing how we learn and build with things - I've tried to be honest here about tools I could
use without LLM assistance. However, _for instance_, I use Rust for my personal projects as I know
enough about it to maintain it, review it, and spot if LLMs have done something hideous or worked
their way into an antipattern.

/ Daily: #daily.join(", ").
/ Strong: #strong-skills.join(", ").
/ Worked with: #worked-with.join(", "), and many, many more...

= Education

#job(role: [Computer Science & Cybernetics], org: [University of Reading])[
  - Did two years, and won a competition for my embedded systems work in the second, then left to
    start working. I loved practicals over theory, and writing code over sitting in lectures, and
    whilst university gave me access to some brilliant minds, as soon as I moved to Brighton and
    started freelancing, I started really having fun.
]

= Who is James?

Computers aren't a job I go to. They're part of how I'm built. I shoot photography, street
portraits mostly these days, which began as urban exploration in Berlin and slowly turned the lens
on the people. I cycle, and I care about the freedom it gives people. Music and audio matter to me.
I go out of my way to find weird little bands nobody has told me about yet, and I would rather
wander into somewhere and talk to a person than have an algorithm hand it to me. I still think
technology can be the thing that gives you back control of your own existence, and people are
starting to notice. So I run my own homelab and my own music collection, and I built my own audio
player, because nothing this close to the heart should live at the pleasure of a large corporation.
Everyone should have a choice.

I follow current affairs closely, especially where the technology is.

= Less Recent Work

#job(
  role: [Senior Frontend Developer],
  org: [#link("https://www.citysprint.co.uk")[On The Dot] (formerly LastMileLink)],
  from: 2017,
  to: 2018,
  skills: (
    "React",
    "TypeScript",
    "Redux",
    "redux-observable",
    "Go",
    "Node.js",
    "AWS Lambda",
    "API Gateway",
    "Apigee",
    "Auth0",
    "Swagger",
  ),
)[
  - Worked on the frontend, mainly the allocation UI that controllers used to assign deliveries and
    bookings to couriers.
  - Helped refactor the entire codebase onto React 16 and Redux, with redux-observable for side
    effects.
  - Started taking on backend projects too, and took ownership of authentication (Auth0),
    authorisation (Lambda and JWT), user management, and automated API aggregation using Swagger,
    API Gateway and Apigee.
]

#job(
  role: [Lead Frontend Developer],
  org: link("https://www.actito.com")[SmartFocus],
  from: 2015,
  to: 2017,
  skills: (
    "React",
    "AngularJS",
    "Redux",
    "flux",
    "Node.js",
    "Express",
    "WebSockets",
    "ZeroMQ",
    "Redis",
    "C++",
    "C#",
    ".NET",
    "Qt",
  ),
)[
  - Built and rebuilt a vast amount of the frontend code and internal services, as a lead engineer
    in the innovation and frontend teams at this London marketing tech company.
  - Architected and built three of their main products in React, Redux and Node.js, mentored the
    other engineers, and set patterns and practices the wider technical team took on.
  - Got stuck in whenever a problem needed database architecture, system design, or input on UX and
    product design, and learned whatever else was necessary to solve it.
]

#job(
  role: [Lead Frontend Developer],
  org: [Bootbag],
  from: 2014,
  to: 2015,
  skills: ("React", "flux", "WebSockets", "CSS", "HTML"),
)[
  - Prototyped and built the frontend for a startup in React, back when React was in its infancy.
]

#job(
  role: [Technical Director],
  org: [Links Creative],
  from: 2013,
  to: 2015,
  skills: (
    "Django",
    "PHP",
    "AngularJS",
    "jQuery",
    "Node.js",
    "Express",
    "C#",
    ".NET",
    "Linux",
    "nginx",
  ),
)[
  - Took projects from ideas in clients' heads to fully developed products for a small Brighton
    agency, mainly using Django, AngularJS, jQuery and PHP.
]

#job(
  role: [Web Developer],
  org: [Freelance],
  from: 2010,
  to: 2013,
  skills: ("PHP", "Django", "Flask", "AngularJS", "jQuery", "Node.js", "Linux", "nginx", "Apache"),
)[
  - Moved to Brighton and dropped myself in the deep end, where I had to learn to network, manage
    projects, and improve my technical skills fast enough to meet demand.
]

#job(
  role: [Web Developer],
  org: [Primrose London],
  from: 2009,
  to: 2010,
  skills: ("PHP", "Linux", "Active Directory", "Git"),
)[
  - Furthered my knowledge of PHP and systems administration, integrated the Linux servers with
    Active Directory, and set up version control using Git.
]

#job(
  role: [PHP Developer / Sysadmin],
  org: [The Escape Committee],
  from: 2007,
  to: 2009,
  skills: ("PHP", "MySQL", "Gentoo", "Linux", "Apache", "Asterisk"),
)[
  - Did web development and systems administration, including getting my head around the Asterisk
    phone systems.
]
