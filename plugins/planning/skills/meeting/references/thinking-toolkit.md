# Thinking toolkit for meetings

Question-asking tools from Elon Musk (SpaceX/Tesla) and the PayPal Mafia (Peter Thiel, Max Levchin, Reid Hoffman, Keith Rabois and others).
They are here to produce better decisions, not to name-drop famous people.

## How to use

- For each agenda item, pick **1–2 lenses** that genuinely fit, and ask them as questions. Don't lecture on the theory.
- This table helps choose:

| Situation in the meeting | Lenses that help |
|---|---|
| "We need features A, B, C, D" / scope creep | 5-step algorithm steps 1–2, the best part is no part |
| Costs are high / "that's just the market price" | First principles, idiot index, transaction costs (PayPal ACH) |
| Launching a new product / looking for opportunity | The truth few agree with, Thiel's 7 questions, small market first |
| How to reach customers | Distribution, embed where customers already are (eBay, YouTube embeds) |
| Unsure whether people will use it | Launch embarrassingly early, watch real behavior (PalmPilot → email, Yelp) |
| Only looking at the upside | The risk that could kill the company (PayPal's fraud) |
| Dividing work / team | One thing rule, barrels vs ammunition, every requirement has an owner |
| Eager to automate / scale | The order of the 5 steps (automate comes last) |

---

## Part 1: Elon Musk's engineering principles

### First principles
Break the problem down to fundamental facts (physics, raw materials, time, money) and build the answer back up, instead of reasoning by analogy ("others do it this way, the market price is X").
An example Musk often tells: battery packs cost a lot per kWh on the market, but working from the raw materials (cobalt, nickel, aluminum, carbon) bought directly on a metals exchange, the cost is several times lower. That gap is the opportunity.
- **Ask:** "If nobody had ever done this before, how would we work it out from scratch?" / "Which constraints are real, and which are just convention?"
- The laws of physics (plus law and safety) are real constraints; everything else is a "recommendation"

### The 5-step algorithm (in order)
Musk has said he ran it backwards on the Model 3 production line: automating first, then discovering that many steps shouldn't have existed at all.

1. **Make the requirements less dumb.** Every requirement can be wrong, even from smart people (especially dangerous, because nobody dares question them). Each one needs **a named person as owner**, not a vague "legal" or "the customer"
   - **Ask:** "Who set this requirement? What would actually happen without it?"
2. **Delete the part or process (components, steps, features).** If you don't end up adding back at least ~10%, you didn't delete enough
   - **Ask:** "If we had to cut half of this scope, what would remain?"
3. **Simplify and optimize**, only after deleting. The most common mistake of smart people is optimizing something that shouldn't exist
4. **Accelerate cycle time.** Every process can go faster, but only after steps 1–3; otherwise you're just digging the hole faster
5. **Automate**, last

### The best part is no part, the best process is no process
Every part, step or feature has a cost: it needs maintaining, it can break, it slows things down.
- **Ask:** "What does this give the customer that they can't do without?"

### Idiot index
The ratio of finished-item cost ÷ raw-material cost. If it's very high, there's hidden inefficiency (or a business opportunity).
- **Ask:** "What does the real cost of this consist of? Which part is unreasonably expensive?"

### Iterate fast, test for real
SpaceX lets test rockets blow up to learn faster than endless paper analysis. This works when **failure is cheap and hurts no one**.
- **Ask:** "What is the cheapest, fastest test that would tell us we're wrong?"

**Caution:** Musk's deadlines often slip. Use urgency as a push, but in the decision notes use timeframes the user believes are actually achievable.

---

## Part 2: PayPal Mafia — the lessons few people talk about

What people remember is "PayPal sold to eBay for $1.5B, then its alumni built Tesla, SpaceX, LinkedIn, YouTube, Yelp, Palantir."
But what actually kept PayPal alive was the boring stuff nobody saw:

### 1. Fraud was the risk that nearly killed the company, then became its moat
In 2000–2001 PayPal was losing so much money to fraud that it might not have survived. Max Levchin and his team built a fraud-detection system (known as IGOR) in which computers screened transactions and human analysts judged the borderline cases. Competitors without such a system were overrun by fraud, while PayPal ended up with lower costs per transaction. Thiel later took this "human + machine" approach as the starting idea for Palantir.
- **Ask:** "What would kill this business if it happened? If we handled it better than anyone, could it become a wall against competitors?"

### 2. Invisible transaction costs
Credit-card fees ate almost all the margin, so PayPal worked to get users to fund payments from bank accounts (ACH), which is far cheaper. Unit economics improved through operations, not flashy features.
- **Ask:** "What is the real cost per unit? If we grew 100x, which cost would blow up?"

### 3. Watch what users actually do, not what you intended
Confinity started with money transfers between PalmPilots over infrared, but noticed people using the web-based email payment feature (built only as a demo), especially eBay sellers, so it dropped the original product and went that way.
Yelp (Jeremy Stoppelman, funded by Levchin) also started with an email-based recommendation-request system nobody used, but noticed people liked writing reviews unprompted.
- **Ask:** "Do we have evidence from real behavior, or only what people say they would do?"

### 4. Distribution matters as much as product
- PayPal paid new sign-ups and referrers cash bonuses (starting at $20, later $10). Expensive, but it bought viral growth faster than competitors
- It made it easy for eBay sellers to add a "PayPal accepted" logo to their listings, so every listing became a free billboard
- YouTube (Chad Hurley, Steve Chen, Jawed Karim) built a video player that could be embedded on other sites (like MySpace), going where people already were
- **Ask:** "Where will the first 100 customers come from? Can this product spread itself? What does acquiring one customer cost compared with what that customer is worth?"

### 5. Win a small market outright first (Thiel, *Zero to One*)
PayPal didn't start with "everyone in the world" but with a few thousand power sellers on eBay, dominating that group before expanding.
"Competition is for losers": in markets where everyone fights, profits go to zero. X.com (Musk) and Confinity (Thiel/Levchin), after fierce competition, chose to merge rather than fight to the death.
- **Ask:** "What is the smallest group we can completely own? Are we entering a market where people are already fighting?"

### 6. The truth most people disagree with (Thiel)
"What important truth do very few people agree with you on?" Great businesses are built on "secrets" others overlook.
**The 7 questions every business must answer:** Engineering (is the technology 10x better?), Timing (why now?), Monopoly (starting with a big share of a small market?), People (the right team?), Distribution (how will it sell?), Durability (defensible in 10–20 years?), Secret (do we see an opportunity others don't?)
- Use these when deciding whether to build a new product. Any question that can't be answered is a risk to record under "Assumptions to validate"

### 7. Launch early enough to be embarrassed (Reid Hoffman)
"If you are not embarrassed by the first version of your product, you've launched too late."
- **Ask:** "What is the smallest version that still tests the core assumption?"

### 8. People and dividing work
- **One thing rule (Thiel):** early on, PayPal gave each person one clearly defined job and evaluated them on that alone, reducing stepping on toes and making ownership clear
- **Barrels vs ammunition (Keith Rabois):** most people are "ammunition"; people who can take an idea from zero to shipped on their own are "barrels," and they are rare. A company's speed is limited by its number of barrels
- **Argue hard about the work:** PayPal's culture was intense debate with data and reasoning, then fast decisions
- **Ask:** "Who is the single owner of this? Do we have someone who can carry it all the way on their own?"

---

## Keep in mind
- These lenses come from tech startups and large-scale hardware. Adapt them to the user's size and situation (a small shop, a two-person team, or a large organization); don't apply them wholesale
- "Delete" does not apply to legal, safety or personal-data requirements
- If a lens doesn't help the decision at hand, don't use it
