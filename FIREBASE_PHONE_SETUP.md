# Fix: SMS region error (17006) for India (+91)

Error you may see:

```
SMS unable to be sent until this region enabled by the app developer.
status code: 17006
```

Firebase **blocks SMS by default** in many regions until you allow them. For Indian numbers (`+91`), you must enable **India (IN)** in the SMS region policy.

---

## Step 1 — Enable Phone sign-in

1. [Firebase Console](https://console.firebase.google.com/) → project **fir-auth-43e01**
2. **Build** → **Authentication** → **Sign-in method**
3. **Phone** → **Enable** → Save

---

## Step 2 — Allow India in SMS region policy (required)

1. **Authentication** → **Settings** (tab at top, not Sign-in method)
2. Scroll to **SMS region policy**
3. Select **Allow** (allowlist — only listed regions can receive SMS)
4. Click **Select regions** (or **Add region**)
5. Search and add **India (IN)**
6. **Save**

> For new Firebase projects, the default policy may allow **no** regions. You must explicitly add every country you use (e.g. IN for +91).

---

## Step 3 — Wait and retry

Policy changes can take **1–2 minutes**. Then:

```powershell
flutter run
```

Enter your number again and tap **Send OTP**.

---

## Fix: BILLING_NOT_ENABLED (error 17499)

Error you may see:

```
BILLING_NOT_ENABLED
status code: 17499
An internal error has occurred. [ BILLING_NOT_ENABLED ]
```

**Real phone numbers** (like `+919361947504`) need the **Blaze (pay-as-you-go)** plan. The free **Spark** plan cannot send production SMS.

### Option A — Enable Blaze (real SMS to any number)

1. [Firebase Console](https://console.firebase.google.com/project/fir-auth-43e01/usage/details) → **Upgrade** (bottom left) or **Spark plan** → **Upgrade project**
2. Select **Blaze** → **Continue**
3. Link a **Google Cloud billing account** (credit/debit card)
4. Complete upgrade (no charge until you use paid services)
5. Wait a few minutes, then send OTP again

**Cost note:** Phone Auth SMS is billed per message (varies by country; India is typically a few paise/cents per SMS). Firebase’s free tier may include a small monthly SMS allowance on Blaze — check [Firebase pricing](https://firebase.google.com/pricing).

Also ensure:
- **Phone** sign-in is enabled
- **India (IN)** is in SMS region policy (see Step 2 above)

### Option B — Stay on Spark (free, no billing)

Use **test phone numbers** only (no real SMS sent):

1. **Authentication** → **Sign-in method** → **Phone**
2. Scroll to **Phone numbers for testing** → **Add phone number**
3. Example:

| Phone number      | Verification code |
|-------------------|-------------------|
| +91 9361947504    | 123456            |

4. In the app, enter **9361947504** with country **+91**, tap Send OTP, then enter **123456**

Test numbers work on Spark without Blaze and without SMS charges.

---

## Optional — Example test number (Spark / free)

| Phone number   | OTP    |
|----------------|--------|
| +91 9999999999 | 123456 |

Add your own number in the console if you want to test with `9361947504`.

---

## Still failing?

- **17499 / BILLING_NOT_ENABLED** → Upgrade to Blaze OR use test phone numbers
- **17006 / region** → Add **India (IN)** under SMS region policy
- Confirm **Phone** provider is enabled

---

## Direct link

Firebase Auth settings (replace project if needed):

https://console.firebase.google.com/project/fir-auth-43e01/authentication/settings
