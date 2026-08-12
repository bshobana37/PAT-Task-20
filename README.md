# PAT Task-20 — Robot Framework Automation Framework (Sauce Demo)

A keyword-driven **Robot Framework** automation framework for the
[Sauce Demo](https://www.saucedemo.com/) e-commerce application, built with
**SeleniumLibrary** for web interaction and **BuiltIn**, **Collections** and
**String** for standard operations.

**Result: 4 tests, 4 passed, 0 failed.**

---

## Test cases

| # | Test case | Tags | What it verifies |
|---|-----------|------|------------------|
| 1 | `Login With Valid Credentials` | positive, smoke, login | Logs in as `standard_user` / `secret_sauce` and verifies the user lands on the **products page** (inventory container present, heading reads "Products", URL is `/inventory.html`) |
| 2 | `Login With Invalid Credentials Shows Error` | negative, login | Attempts an invalid login and verifies the **error message** is displayed and the inventory never renders |
| 3 | `Add A Product To The Cart` | positive, cart | After a valid login, adds a product and verifies it is **correctly listed in the cart** (badge shows 1, cart holds exactly 1 item, the product name matches) |
| 4 | `Checkout With Multiple Products` | positive, cart, checkout, end-to-end | Adds **three** products, proceeds to checkout and verifies the **correct items and quantities** appear in the checkout summary, plus a monetary total |

---

## Keyword-driven design

The test cases contain no locators, no waits and no browser calls — every
step is a business action:

```robotframework
Test Case 3 - Add A Product To The Cart
    Login With Valid Credentials
    Verify User Is On Products Page
    Add Product To Cart    ${PRODUCT_1}
    Verify Cart Badge Shows    1
    Open The Cart
    Verify Cart Contains Number Of Items    1
    Verify Product Is Listed In Cart    ${PRODUCT_1}
```

### Reusable keywords

| Group | Keywords |
|-------|----------|
| **Browser** | `Open Browser To Sauce Demo`, `Close The Browser` |
| **Helpers** | `Click Element With JavaScript`, `Input Text With JavaScript` |
| **Login** | `Enter Username`, `Enter Password`, `Submit Login Form`, `Login With Credentials`, `Login With Valid Credentials`, `Login With Invalid Credentials` |
| **Verification** | `Verify User Is On Products Page`, `Verify Error Message Is Displayed` |
| **Cart** | `Add Product To Cart`, `Verify Cart Badge Shows`, `Open The Cart`, `Verify Product Is Listed In Cart`, `Get Cart Item Names`, `Verify Cart Contains Number Of Items`, `Verify Each Item Quantity Is` |
| **Checkout** | `Proceed To Checkout`, `Fill Checkout Information`, `Verify Checkout Summary Contains Product`, `Verify Checkout Summary Shows Total` |

`Add Product To Cart` builds its locator from the product name at run time —
`"Sauce Labs Backpack"` becomes `add-to-cart-sauce-labs-backpack` — so one
keyword handles every product on the catalogue.

### Declared variables

All URLs, credentials, expected values, product names, checkout details and
locators live in `resources/variables.robot`.

---

## Project structure

```
PAT-Task-20-RobotFramework-SauceDemo/
├── resources/
│   ├── variables.robot        # URL, credentials, expected values, all locators
│   └── keywords.robot         # the reusable keyword library
├── tests/
│   └── saucedemo_tests.robot  # the four test cases
├── results/
│   ├── report.html            # Robot Framework report
│   ├── log.html               # step-by-step execution log
│   └── output.xml             # machine-readable results
└── requirements.txt
```

## Setup and running

```bash
pip install -r requirements.txt
```

```bash
# visible browser
robot --outputdir results tests/saucedemo_tests.robot

# headless
robot --variable HEADLESS:True --outputdir results tests/saucedemo_tests.robot

# a single test case, or by tag
robot --test "Test Case 3 - Add A Product To The Cart" --outputdir results tests/saucedemo_tests.robot
robot --include negative --outputdir results tests/saucedemo_tests.robot
```

---

## Implementation notes — two real problems solved

**1. React swallows native clicks.** Sauce Demo is a React application, and in
recent headless Chrome builds a native WebDriver click on its buttons is
silently discarded — the click reports success but no React handler fires.
Every state-changing click therefore goes through `Click Element With
JavaScript`, which dispatches the event React actually listens for.

**2. React discards typed keystrokes on the checkout form.** Test Case 4 first
failed with `Element 'id:checkout_summary_container' not visible after 20
seconds`, because the name fields were still empty when Continue was pressed.
`Input Text With JavaScript` assigns the value through React's own
`HTMLInputElement.prototype.value` setter and dispatches an `input` event, so
the value sticks.

**3. Library imports matter.** An earlier run failed with `No keyword with
name 'Convert To Lower Case' found` — that keyword lives in the **String**
library, which has to be imported explicitly alongside BuiltIn.

> The credentials (`standard_user` / `secret_sauce`) are printed on the Sauce
> Demo login page itself, so they are test fixtures rather than secrets.
