// AI-assisted change: Simplifies the Arabic prototype and makes meal selection explicit while keeping QR and payment actions simulated.
import { useEffect, useMemo, useState, type ReactNode } from "react";
import {
  ArrowLeft,
  ArrowRight,
  Check,
  ChevronLeft,
  CircleHelp,
  Globe,
  History,
  Home,
  Info,
  List,
  LocateFixed,
  LogOut,
  Map as MapIcon,
  Minus,
  Navigation,
  Phone,
  Plus,
  QrCode,
  ScanLine,
  Search,
  Settings,
  ShieldCheck,
  Store,
  UserRound,
  UtensilsCrossed,
  X,
} from "lucide-react";

/* ---------- core/theme ---------- */

type Role = "sponsor" | "guest" | "restaurant";
type Screen =
  | "splash"
  | "onboarding"
  | "roles"
  | "login"
  | "home"
  | "discover"
  | "details"
  | "quantity"
  | "payment"
  | "sponsorScan"
  | "success"
  | "guestQr"
  | "redeemed"
  | "scanner"
  | "confirm"
  | "history"
  | "profile"
  | "menu";

const IMG = {
  table: "/assets/jordanian-table.png",
  chicken: "/assets/chicken-rice.png",
  falafel: "/assets/falafel.png",
  storefront: "/assets/storefront.png",
};

const ar = (n: number, digits = 0) =>
  n.toLocaleString("ar-EG", { minimumFractionDigits: digits, maximumFractionDigits: digits });
const jod = (n: number) => `${ar(n, 2)} د.أ`;
const pad = (n: number) => n.toLocaleString("ar-EG", { minimumIntegerDigits: 2 });
const meals = (n: number) =>
  n === 1
    ? "وجبة واحدة"
    : n === 2
      ? "وجبتان"
      : n >= 3 && n <= 10
        ? `${ar(n)} وجبات`
        : `${ar(n)} وجبة`;
const allowanceLabel = (n: number) =>
  n === 0
    ? "لا توجد عزومات متبقية"
    : n === 1
      ? "عزومة واحدة متاحة"
      : n === 2
        ? "عزومتان متاحتان"
        : `${ar(n)} عزومات متاحة`;

/* ---------- mock data ---------- */

type Restaurant = {
  id: number;
  name: string;
  area: string;
  price: number;
  image: string;
  original: boolean;
  open: boolean;
  hours: string;
  phone: string;
  distance: number;
  pos: [string, string];
};

type Meal = { name: string; desc: string; image: string; available: boolean; pending?: boolean };

const restaurants: Restaurant[] = [
  {
    id: 1,
    name: "دار عزوتي",
    area: "جبل اللويبدة",
    price: 2,
    image: IMG.storefront,
    original: true,
    open: true,
    hours: "١٢ م – ١١ م",
    phone: "+962 6 555 0134",
    distance: 0.8,
    pos: ["58%", "30%"],
  },
  {
    id: 2,
    name: "مذاق البلد",
    area: "الشميساني",
    price: 2.5,
    image: IMG.chicken,
    original: false,
    open: true,
    hours: "١١ ص – ١٠ م",
    phone: "+962 6 555 0178",
    distance: 2.4,
    pos: ["22%", "22%"],
  },
  {
    id: 3,
    name: "فلافل الدوّار",
    area: "جبل عمّان",
    price: 1.5,
    image: IMG.falafel,
    original: false,
    open: true,
    hours: "٧ ص – ٤ م",
    phone: "+962 6 555 0192",
    distance: 1.6,
    pos: ["36%", "46%"],
  },
  {
    id: 4,
    name: "سفرة عمّان",
    area: "الصويفية",
    price: 3,
    image: IMG.table,
    original: true,
    open: false,
    hours: "١ م – ١٢ ص",
    phone: "+962 6 555 0110",
    distance: 4.1,
    pos: ["74%", "52%"],
  },
];

const baseMenus: Record<number, Meal[]> = {
  1: [
    { name: "منسف بلدي", desc: "لحم بلدي، أرز، جميد، خبز شراك", image: IMG.table, available: true },
    {
      name: "دجاج مشوي مع الأرز",
      desc: "نصف دجاجة، أرز متبّل، سلطة، خبز",
      image: IMG.chicken,
      available: true,
    },
    {
      name: "فلافل متكاملة",
      desc: "فلافل، حمّص، سلطة، مخللات، خبز",
      image: IMG.falafel,
      available: false,
    },
  ],
  2: [
    {
      name: "دجاج مشوي مع الأرز",
      desc: "نصف دجاجة، أرز متبّل، سلطة، خبز",
      image: IMG.chicken,
      available: true,
    },
    {
      name: "كفتة مع الأرز",
      desc: "كفتة مشوية، أرز، سلطة موسمية",
      image: IMG.table,
      available: true,
    },
  ],
  3: [
    {
      name: "فلافل متكاملة",
      desc: "فلافل، حمّص، سلطة، مخللات، خبز",
      image: IMG.falafel,
      available: true,
    },
    {
      name: "صحن حمّص وفول",
      desc: "حمّص، فول، زيت زيتون، خبز طابون",
      image: IMG.falafel,
      available: true,
    },
  ],
  4: [
    { name: "منسف بلدي", desc: "لحم بلدي، أرز، جميد، خبز شراك", image: IMG.table, available: true },
    {
      name: "مقلوبة دجاج",
      desc: "أرز، دجاج، خضار مقلية، لبن",
      image: IMG.chicken,
      available: true,
    },
  ],
};

// Illustrative policy, not an approved allowance or operating rule.
const DEMO_POLICY = { allowance: 3, remaining: 2, resetDays: 12, qrSeconds: 300 };

/* ---------- core/widgets ---------- */

function Logo({ size = "md" }: { size?: "sm" | "md" | "lg" }) {
  return <img className={`logo logo-${size}`} src="/assets/ezwitti-logo.png" alt="عزوتي" />;
}

function Button({
  children,
  onClick,
  variant = "primary",
  disabled,
}: {
  children: ReactNode;
  onClick?: () => void;
  variant?: "primary" | "dark" | "outline" | "ghost" | "light";
  disabled?: boolean;
}) {
  return (
    <button className={`btn btn-${variant}`} onClick={onClick} disabled={disabled}>
      {children}
    </button>
  );
}

function TopBar({
  title,
  onBack,
  trailing,
}: {
  title?: string;
  onBack?: () => void;
  trailing?: ReactNode;
}) {
  return (
    <header className="topbar">
      {onBack ? (
        <button className="round-btn" onClick={onBack} aria-label="رجوع">
          <ArrowRight size={20} />
        </button>
      ) : (
        <span className="round-spacer" />
      )}
      {title && <h1>{title}</h1>}
      {trailing ?? <span className="round-spacer" />}
    </header>
  );
}

function QR({ seed = 7, size = 216 }: { seed?: number; size?: number }) {
  const n = 25;
  const cells = useMemo(() => {
    const out: [number, number][] = [];
    let s = seed * 7919;
    const inFinder = (x: number, y: number) =>
      (x < 8 && y < 8) || (x > n - 9 && y < 8) || (x < 8 && y > n - 9);
    for (let y = 0; y < n; y++)
      for (let x = 0; x < n; x++) {
        s = (s * 9301 + 49297) % 233280;
        if (!inFinder(x, y) && s / 233280 > 0.5) out.push([x, y]);
      }
    return out;
  }, [seed]);
  const finder = (x: number, y: number) => (
    <g key={`${x}-${y}`}>
      <rect x={x} y={y} width={7} height={7} rx={1.6} fill="currentColor" />
      <rect x={x + 1} y={y + 1} width={5} height={5} rx={1.1} fill="#fff" />
      <rect x={x + 2} y={y + 2} width={3} height={3} rx={0.8} fill="currentColor" />
    </g>
  );
  return (
    <svg
      className="qr"
      viewBox={`0 0 ${n} ${n}`}
      width={size}
      height={size}
      role="img"
      aria-label="رمز QR تجريبي"
    >
      {cells.map(([x, y]) => (
        <rect
          key={`${x}.${y}`}
          x={x + 0.08}
          y={y + 0.08}
          width={0.84}
          height={0.84}
          rx={0.24}
          fill="currentColor"
        />
      ))}
      {finder(0, 0)}
      {finder(n - 7, 0)}
      {finder(0, n - 7)}
    </svg>
  );
}

function Sheet({ children, onClose }: { children: ReactNode; onClose: () => void }) {
  return (
    <div className="sheet-backdrop" onClick={onClose}>
      <div className="sheet" onClick={(e) => e.stopPropagation()}>
        <span className="handle" />
        {children}
      </div>
    </div>
  );
}

function MapCanvas() {
  const blocks = [];
  for (let r = 0; r < 14; r++)
    for (let c = 0; c < 9; c++)
      blocks.push(
        <rect key={`${r}-${c}`} x={-120 + c * 72} y={-60 + r * 70} width={58} height={54} rx={7} />,
      );
  return (
    <svg className="map-svg" viewBox="0 0 390 844" preserveAspectRatio="xMidYMid slice" aria-hidden>
      <rect width="390" height="844" fill="#ECEBE5" />
      <g fill="#F4F3EF" transform="rotate(-14 195 422)">
        {blocks}
      </g>
      <path
        d="M40 330 C 90 290, 160 300, 190 350 S 250 440, 200 470 S 80 450, 40 400 Z"
        fill="#DCE5D5"
      />
      <path d="M300 600 c 40 -20 90 10 80 50 s -60 50 -90 20 s -20 -55 10 -70 z" fill="#DCE5D5" />
      <g fill="none" stroke="#DEDCD4" strokeWidth="17" strokeLinecap="round">
        <path d="M-20 250 C 110 220, 250 300, 420 260" />
        <path d="M120 -20 C 150 200, 120 420, 210 860" />
        <path d="M-20 560 C 120 520, 260 600, 420 520" />
        <path d="M300 -20 C 280 160, 330 300, 260 480" />
      </g>
      <g fill="none" stroke="#FFFFFF" strokeWidth="13" strokeLinecap="round">
        <path d="M-20 250 C 110 220, 250 300, 420 260" />
        <path d="M120 -20 C 150 200, 120 420, 210 860" />
        <path d="M-20 560 C 120 520, 260 600, 420 520" />
        <path d="M300 -20 C 280 160, 330 300, 260 480" />
      </g>
      <path d="M-20 700 C 100 660, 220 720, 420 680" fill="none" stroke="#FFFFFF" strokeWidth="7" />
      <circle cx="140" cy="420" r="15" fill="none" stroke="#FFFFFF" strokeWidth="8" />
      <g fill="#A3A29B" fontSize="10" fontFamily="Tajawal">
        <text x="300" y="215">
          اللويبدة
        </text>
        <text x="70" y="160">
          الشميساني
        </text>
        <text x="190" y="520">
          جبل عمّان
        </text>
        <text x="60" y="640">
          الصويفية
        </text>
      </g>
    </svg>
  );
}

/* ---------- app ---------- */

// Keep component identities stable while countdown state updates.
const RestaurantRow = ({
  r,
  available,
  onOpen,
}: {
  r: Restaurant;
  available: number;
  onOpen: (id: number) => void;
}) => (
  <button className="row-card" onClick={() => onOpen(r.id)}>
    <img src={r.image} alt="" />
    <div className="row-body">
      <div className="row-title">
        <h3>{r.name}</h3>
        {r.original && <span className="tag-original">عزوتي</span>}
      </div>
      <p>
        {r.area} · {ar(r.distance, 1)} كم
      </p>
      <div className="row-meta">
        <span className="price">{jod(r.price)}</span>
        {!r.open ? (
          <span className="avail none">مغلق الآن</span>
        ) : available > 0 ? (
          <span className="avail">{meals(available)} متاحة</span>
        ) : (
          <span className="avail none">لا توجد عزومات</span>
        )}
      </div>
    </div>
  </button>
);

const ScannerView = ({
  title,
  hint,
  onClose,
  onValid,
  onInvalid,
}: {
  title: string;
  hint: string;
  onClose: () => void;
  onValid: () => void;
  onInvalid: () => void;
}) => (
  <>
    <header className="scan-top">
      <button className="round-btn dark" onClick={onClose} aria-label="إغلاق">
        <X size={20} />
      </button>
      <h1>{title}</h1>
      <span className="round-spacer" />
    </header>
    <div className="viewfinder">
      <div className="frame">
        <i />
        <i />
        <i />
        <i />
        <span className="laser" />
      </div>
    </div>
    <p className="scan-hint">{hint}</p>
    <div className="scan-actions">
      <Button variant="light" onClick={onValid}>
        محاكاة رمز صالح
      </Button>
      <button className="link-muted" onClick={onInvalid}>
        محاكاة رمز غير صالح
      </button>
    </div>
  </>
);

export default function App() {
  const [screen, setScreen] = useState<Screen>("splash");
  const [role, setRole] = useState<Role>("sponsor");
  const [draftRole, setDraftRole] = useState<Role>("sponsor");
  const [step, setStep] = useState(0);
  const [inventory, setInventory] = useState<Record<number, number>>({ 1: 18, 2: 7, 3: 12, 4: 0 });
  const [restaurantId, setRestaurantId] = useState(1);
  const [pin, setPin] = useState<number | null>(1);
  const [view, setView] = useState<"map" | "list">("map");
  const [chip, setChip] = useState<"all" | "available" | "near" | "original">("all");
  const [query, setQuery] = useState("");
  const [qty, setQty] = useState(5);
  const [allowance, setAllowance] = useState(DEMO_POLICY.remaining);
  const [allowanceInfo, setAllowanceInfo] = useState(false);
  const [selectedMeal, setSelectedMeal] = useState<string | null>(null);
  const [guestQr, setGuestQr] = useState<{
    restaurantId: number;
    meal: string;
    left: number;
    seed: number;
  } | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [lastMeal, setLastMeal] = useState("");
  const [scan, setScan] = useState<"idle" | "valid" | "invalid">("idle");
  const [confirmStage, setConfirmStage] = useState<"pending" | "qr" | "done">("pending");
  const [paid, setPaid] = useState(false);
  const [confirmLeft, setConfirmLeft] = useState(120);
  const [ownMenu, setOwnMenu] = useState<Meal[]>(baseMenus[1]);
  const [lastSponsor, setLastSponsor] = useState({ restaurantId: 1, qty: 5 });
  const [lastRedeem, setLastRedeem] = useState(1);
  const [sponsorLog, setSponsorLog] = useState([
    { r: 1, q: 5, date: "١٤ حزيران" },
    { r: 2, q: 3, date: "٢ حزيران" },
    { r: 3, q: 10, date: "٢٨ أيار" },
  ]);
  const [guestLog, setGuestLog] = useState([
    { r: 3, meal: "فلافل متكاملة", date: "١٠ حزيران", time: "١:٢٠ م" },
  ]);
  const [restaurantLog, setRestaurantLog] = useState([
    { type: "out" as const, q: 1, time: "٦:٤٢ م" },
    { type: "in" as const, q: 5, time: "٥:١٠ م" },
    { type: "out" as const, q: 1, time: "٣:٠٥ م" },
    { type: "in" as const, q: 10, time: "١٢:٣٠ م" },
  ]);

  const restaurant = restaurants.find((r) => r.id === restaurantId)!;

  useEffect(() => {
    if (screen !== "splash") return;
    const t = window.setTimeout(() => setScreen("onboarding"), 800);
    return () => window.clearTimeout(t);
  }, [screen]);

  useEffect(() => {
    const t = window.setInterval(() => {
      setGuestQr((q) => (q && q.left > 0 ? { ...q, left: q.left - 1 } : q));
      setConfirmLeft((v) => (v > 0 ? v - 1 : 0));
    }, 1000);
    return () => window.clearInterval(t);
  }, []);

  const go = (s: Screen) => {
    setScan("idle");
    setScreen(s);
  };
  const openRestaurant = (id: number) => {
    setRestaurantId(id);
    setSelectedMeal(null);
    go("details");
  };
  const enterAs = (r: Role) => {
    setRole(r);
    setPin(1);
    setView("map");
    go("home");
  };

  const filtered = restaurants.filter((r) => {
    if (query && !r.name.includes(query) && !r.area.includes(query)) return false;
    if (chip === "available") return inventory[r.id] > 0 && r.open;
    if (chip === "near") return r.distance < 2;
    if (chip === "original") return r.original;
    return true;
  });

  const issueQr = (id: number) => {
    if (!selectedMeal || allowance === 0 || inventory[id] === 0) return;
    setGuestQr({
      restaurantId: id,
      meal: selectedMeal,
      left: DEMO_POLICY.qrSeconds,
      seed: Math.floor(Math.random() * 90) + 3,
    });
    go("guestQr");
  };

  const redeemGuest = () => {
    if (!guestQr) return;
    if (guestQr.left === 0 || allowance === 0 || inventory[guestQr.restaurantId] === 0) {
      setNotice("تعذّر استخدام الرمز. تحقّق من الصلاحية وتوفّر الوجبة، ثم أعد المحاولة.");
      return;
    }
    const menu = guestQr.restaurantId === 1 ? ownMenu : baseMenus[guestQr.restaurantId];
    if (!menu.some((meal) => meal.name === guestQr.meal && meal.available && !meal.pending)) {
      setRestaurantId(guestQr.restaurantId);
      setGuestQr(null);
      setSelectedMeal(null);
      go("details");
      setNotice("لم تعد الوجبة متاحة. اختر وجبة أخرى من القائمة.");
      return;
    }
    const id = guestQr.restaurantId;
    setInventory((inv) => ({ ...inv, [id]: Math.max(0, inv[id] - 1) }));
    setAllowance((a) => Math.max(0, a - 1));
    setGuestLog((l) => [{ r: id, meal: guestQr.meal, date: "اليوم", time: "الآن" }, ...l]);
    setLastRedeem(id);
    setLastMeal(guestQr.meal);
    setGuestQr(null);
    go("redeemed");
  };

  const completeSponsorship = () => {
    setInventory((inv) => ({ ...inv, [restaurantId]: inv[restaurantId] + qty }));
    setSponsorLog((l) => [{ r: restaurantId, q: qty, date: "اليوم" }, ...l]);
    setLastSponsor({ restaurantId, qty });
    go("success");
  };

  /* ---------- screens ---------- */

  const onboarding = [
    { img: IMG.table, title: "وجبة تجمعنا", text: "ادعُ غيرك إلى وجبة، أو كن معزومًا." },
    {
      img: IMG.storefront,
      title: "عزومتك أقرب مما تتخيل",
      text: "اكتشف المطاعم المشاركة والعزومات المتاحة قربك.",
    },
    {
      img: IMG.chicken,
      title: "وجبة بمحبة، دون تعقيد",
      text: "ادعُ غيرك أو استمتع بعزومة، بخطوات بسيطة.",
    },
  ];

  const roleOptions: { id: Role; title: string; text: string; img: string }[] = [
    { id: "sponsor", title: "عازم", text: "أدعو غيري إلى وجبة.", img: IMG.table },
    { id: "guest", title: "معزوم", text: "أختار وجبة متاحة.", img: IMG.chicken },
    { id: "restaurant", title: "مطعم", text: "أقدّم وجبات عبر عزوتي.", img: IMG.storefront },
  ];

  let content: ReactNode = null;

  switch (screen) {
    case "splash":
      content = (
        <main className="splash" onClick={() => setScreen("onboarding")}>
          <Logo size="lg" />
          <span className="rule" />
          <p>كلُّنا عازمون، وكلُّنا معزومون</p>
        </main>
      );
      break;

    case "onboarding": {
      const o = onboarding[step];
      content = (
        <main className="onboarding">
          <div className="ob-media">
            <img key={o.img} src={o.img} alt="" />
            <div className="ob-progress">
              {onboarding.map((_, i) => (
                <i key={i} className={i <= step ? "on" : ""} />
              ))}
            </div>
            <button className="ob-skip" onClick={() => setScreen("roles")}>
              تخطٍّ
            </button>
          </div>
          <div className="ob-copy">
            <h1>{o.title}</h1>
            <p>{o.text}</p>
          </div>
          <div className="ob-actions">
            {step > 0 && (
              <button
                className="round-btn lg"
                onClick={() => setStep(step - 1)}
                aria-label="السابق"
              >
                <ArrowRight size={20} />
              </button>
            )}
            <Button onClick={() => (step < 2 ? setStep(step + 1) : setScreen("roles"))}>
              {step < 2 ? "التالي" : "ابدأ"}
            </Button>
          </div>
        </main>
      );
      break;
    }

    case "roles":
      content = (
        <main className="screen roles">
          <Logo size="sm" />
          <h1 className="display">كيف تودّ الانضمام؟</h1>
          <div className="role-list">
            {roleOptions.map((o) => (
              <button
                key={o.id}
                className={`role-option ${draftRole === o.id ? "selected" : ""}`}
                onClick={() => setDraftRole(o.id)}
              >
                <img src={o.img} alt="" />
                <span className="role-text">
                  <b>{o.title}</b>
                  <small>{o.text}</small>
                </span>
                <span className="radio">
                  {draftRole === o.id && <Check size={14} strokeWidth={3} />}
                </span>
              </button>
            ))}
          </div>
          <div className="bottom-actions">
            <Button onClick={() => go("login")}>متابعة</Button>
          </div>
        </main>
      );
      break;

    case "login":
      content = (
        <main className="screen login">
          <TopBar onBack={() => go("roles")} />
          <h1 className="display">تسجيل الدخول</h1>
          <p className="lead">بيانات توضيحية لتجربة التطبيق. لن تُرسل رسالة تحقق.</p>
          <label className="field-label">رقم الهاتف</label>
          <div className="field phone">
            <span dir="ltr">+962</span>
            <input dir="ltr" inputMode="tel" defaultValue="79 123 4567" aria-label="رقم الهاتف" />
          </div>
          <label className="field-label">رمز التحقق</label>
          <div className="otp" dir="ltr">
            {["4", "8", "2", "6"].map((d, i) => (
              <span key={i}>{d}</span>
            ))}
          </div>
          <div className="bottom-actions">
            <Button onClick={() => enterAs(draftRole)}>دخول</Button>
            <Button variant="ghost">إنشاء حساب</Button>
          </div>
        </main>
      );
      break;

    case "home":
      if (role === "sponsor") {
        content = (
          <main className="screen">
            <header className="greet">
              <div>
                <small>مساء الخير</small>
                <h1>أهلًا، محمد</h1>
              </div>
              <Logo size="sm" />
            </header>
            <section className="hero" style={{ backgroundImage: `url(${IMG.table})` }}>
              <div>
                <h2>ادعُ إلى وجبة</h2>
                <Button variant="light" onClick={() => go("discover")}>
                  اختر مطعمًا
                  <ArrowLeft size={18} />
                </Button>
              </div>
            </section>
            <div className="section-head">
              <h2>مطاعم قريبة</h2>
              <button onClick={() => go("discover")}>عرض الكل</button>
            </div>
            {restaurants
              .filter((r) => r.open)
              .slice(0, 3)
              .map((r) => (
                <RestaurantRow
                  key={r.id}
                  r={r}
                  available={inventory[r.id]}
                  onOpen={openRestaurant}
                />
              ))}
          </main>
        );
      } else if (role === "guest") {
        const activeR = guestQr && restaurants.find((r) => r.id === guestQr.restaurantId);
        content = (
          <main className="screen">
            <header className="greet">
              <div>
                <small>أهلًا بك، سارة</small>
                <h1>اختر وجبتك</h1>
              </div>
              <Logo size="sm" />
            </header>
            {guestQr && activeR && guestQr.left > 0 && (
              <button className="active-qr" onClick={() => go("guestQr")}>
                <span className="mini-qr">
                  <QR seed={guestQr.seed} size={40} />
                </span>
                <span>
                  <b>رمز عزومتك</b>
                  <small>{activeR.name}</small>
                </span>
                <em dir="ltr">
                  {pad(Math.floor(guestQr.left / 60))}:{pad(guestQr.left % 60)}
                </em>
              </button>
            )}
            <section className="allowance">
              <div className="allowance-head">
                <small>رصيدك للفترة الحالية</small>
                <button onClick={() => setAllowanceInfo(true)} aria-label="عن الرصيد">
                  <Info size={18} />
                </button>
              </div>
              <div className="allowance-value">
                <span>{allowanceLabel(allowance)}</span>
              </div>
              <small className="renew">
                تتجدّد بعد {ar(DEMO_POLICY.resetDays)} يومًا · بيانات توضيحية
              </small>
            </section>
            <Button onClick={() => go("discover")} disabled={allowance === 0}>
              {allowance === 0 ? "استنفدت عزومات هذه الفترة" : "استعرض العزومات المتاحة"}
            </Button>
            <div className="section-head">
              <h2>قريب منك</h2>
              <button onClick={() => go("discover")}>الخريطة</button>
            </div>
            {restaurants
              .filter((r) => r.open && inventory[r.id] > 0)
              .map((r) => (
                <RestaurantRow
                  key={r.id}
                  r={r}
                  available={inventory[r.id]}
                  onOpen={openRestaurant}
                />
              ))}
            {allowanceInfo && (
              <Sheet onClose={() => setAllowanceInfo(false)}>
                <h2 className="sheet-title">عن رصيد العزومات</h2>
                <p className="sheet-text">
                  تحدّد إدارة عزوتي رصيد كل فترة. الأرقام في هذا النموذج توضيحية.
                </p>
                <div className="kv">
                  <span>المتاح</span>
                  <b>{allowanceLabel(allowance)}</b>
                </div>
                <div className="kv">
                  <span>التجديد</span>
                  <b>بعد {ar(DEMO_POLICY.resetDays)} يومًا</b>
                </div>
                <Button onClick={() => setAllowanceInfo(false)}>حسنًا</Button>
              </Sheet>
            )}
          </main>
        );
      } else {
        content = (
          <main className="screen">
            <header className="greet">
              <div>
                <small>مساء الخير</small>
                <h1>دار عزوتي</h1>
              </div>
              <Logo size="sm" />
            </header>
            <section className="balance">
              <small>الرصيد المتاح</small>
              <div>
                <b>{ar(inventory[1])}</b>
                <span>وجبة</span>
              </div>
              <p>سعر الوجبة {jod(2)}</p>
            </section>
            <div className="ops">
              <button className="op op-primary" onClick={() => go("scanner")}>
                <ScanLine size={26} />
                <b>مسح رمز المعزوم</b>
              </button>
              <button
                className="op"
                onClick={() => {
                  setConfirmStage("pending");
                  setPaid(false);
                  go("confirm");
                }}
              >
                <QrCode size={26} />
                <b>تأكيد عزومة</b>
              </button>
            </div>
            <div className="section-head">
              <h2>آخر العمليات</h2>
              <button onClick={() => go("history")}>السجل</button>
            </div>
            <div className="ledger">
              {restaurantLog.slice(0, 3).map((x, i) => (
                <div key={i}>
                  <span>
                    <b>{x.type === "in" ? "عزومة جديدة" : "وجبة مقدَّمة"}</b>
                    <small>{x.time}</small>
                  </span>
                  <em className={x.type}>
                    {x.type === "in" ? "+" : "−"}
                    {ar(x.q)}
                  </em>
                </div>
              ))}
            </div>
          </main>
        );
      }
      break;

    case "discover": {
      const selected = pin ? restaurants.find((r) => r.id === pin) : null;
      content = (
        <main className="discover">
          {view === "map" ? (
            <>
              <MapCanvas />
              {filtered.map((r) => {
                const n = inventory[r.id];
                const state = !r.open || n === 0 ? "empty" : "available";
                return (
                  <button
                    key={r.id}
                    className={`pin ${state} ${r.original ? "original" : ""} ${pin === r.id ? "selected" : ""}`}
                    style={{ right: r.pos[0], top: r.pos[1] }}
                    onClick={() => setPin(r.id)}
                  >
                    {state === "empty" ? "—" : role === "sponsor" ? jod(r.price) : `${ar(n)} متاحة`}
                  </button>
                );
              })}
              <span className="me-dot" />
              <button className="round-btn locate" aria-label="موقعي">
                <LocateFixed size={20} />
              </button>
            </>
          ) : (
            <div className="list-view">
              <p className="count">{ar(filtered.length)} مطاعم</p>
              {filtered.map((r) => (
                <RestaurantRow
                  key={r.id}
                  r={r}
                  available={inventory[r.id]}
                  onOpen={openRestaurant}
                />
              ))}
              {filtered.length === 0 && (
                <div className="empty">
                  <h3>لا توجد نتائج</h3>
                  <p>جرّب بحثًا أو تصفية أخرى.</p>
                </div>
              )}
            </div>
          )}
          <div className="discover-top">
            <div className="search">
              <Search size={18} />
              <input
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="ابحث عن مطعم أو منطقة"
              />
              <button
                className="seg"
                onClick={() => setView(view === "map" ? "list" : "map")}
                aria-label="تبديل العرض"
              >
                {view === "map" ? <List size={18} /> : <MapIcon size={18} />}
              </button>
            </div>
            <div className="chips">
              {(
                [
                  ["all", "الكل"],
                  ["available", "متاح الآن"],
                  ["near", "الأقرب"],
                  ["original", "مطاعم عزوتي"],
                ] as const
              ).map(([id, label]) => (
                <button key={id} className={chip === id ? "on" : ""} onClick={() => setChip(id)}>
                  {label}
                </button>
              ))}
            </div>
          </div>
          {view === "map" && selected && filtered.includes(selected) && (
            <section className="map-card">
              <button className="close" onClick={() => setPin(null)} aria-label="إغلاق">
                <X size={16} />
              </button>
              <div className="map-card-body" onClick={() => openRestaurant(selected.id)}>
                <img src={selected.image} alt="" />
                <div>
                  <h3>{selected.name}</h3>
                  <p>
                    {selected.area} · {ar(selected.distance, 1)} كم
                  </p>
                  <div className="row-meta">
                    <span className="price">{jod(selected.price)}</span>
                    <span
                      className={`avail ${inventory[selected.id] && selected.open ? "" : "none"}`}
                    >
                      {!selected.open
                        ? "مغلق الآن"
                        : inventory[selected.id]
                          ? `${meals(inventory[selected.id])} متاحة`
                          : "لا توجد عزومات"}
                    </span>
                  </div>
                </div>
              </div>
              <Button onClick={() => openRestaurant(selected.id)}>
                {role === "sponsor" ? "اعزم من هذا المطعم" : "شاهد الوجبات"}
              </Button>
            </section>
          )}
        </main>
      );
      break;
    }

    case "details": {
      const r = restaurant;
      const n = inventory[r.id];
      let cta: ReactNode;
      if (role === "sponsor") {
        cta = (
          <Button onClick={() => go("quantity")} disabled={!r.open}>
            {r.open ? "اعزم من هذا المطعم" : "المطعم مغلق الآن"}
          </Button>
        );
      } else if (guestQr) {
        cta = <Button onClick={() => go("guestQr")}>عرض رمزك الحالي</Button>;
      } else if (!r.open || n === 0) {
        cta = <Button disabled>لا توجد عزومات متاحة حاليًا</Button>;
      } else if (allowance === 0) {
        cta = <Button disabled>استنفدت عزومات هذه الفترة</Button>;
      } else {
        cta = (
          <Button onClick={() => issueQr(r.id)} disabled={!selectedMeal}>
            {selectedMeal ? "إصدار رمز العزومة" : "اختر وجبتك من القائمة"}
          </Button>
        );
      }
      content = (
        <main className="details">
          <div className="cover">
            <img src={r.image} alt={r.name} />
            <button className="round-btn floating" onClick={() => go("discover")} aria-label="رجوع">
              <ArrowRight size={20} />
            </button>
          </div>
          <div className="details-body">
            {r.original && <span className="eyebrow">من مطاعم عزوتي</span>}
            <h1>{r.name}</h1>
            <p className="sub">
              {r.area}، عمّان · {ar(r.distance, 1)} كم
            </p>
            <div className="facts">
              <div>
                <small>سعر الوجبة</small>
                <b>{jod(r.price)}</b>
              </div>
              <div>
                <small>المتاح</small>
                <b>{n ? meals(n) : "لا يوجد"}</b>
              </div>
              <div>
                <small>{r.open ? "مفتوح" : "مغلق"}</small>
                <b>{r.hours}</b>
              </div>
            </div>
            <div className="pill-actions">
              <button>
                <Navigation size={16} />
                الاتجاهات
              </button>
              <button>
                <Phone size={16} />
                اتصال
              </button>
            </div>
            <h2 className="block-title">الوجبات</h2>
            <p className="menu-note">جميع الوجبات بسعر موحّد.</p>
            <div className="menu">
              {(r.id === 1 ? ownMenu : baseMenus[r.id]).map((m) => {
                const className = `menu-item ${m.available ? "" : "off"} ${selectedMeal === m.name ? "selected" : ""}`;
                const contents = (
                  <>
                    <div>
                      <h3>{m.name}</h3>
                      <p>{m.desc}</p>
                      {!m.available && <span>غير متاحة اليوم</span>}
                      {role === "guest" && m.available && (
                        <span className="meal-choice">
                          {selectedMeal === m.name ? "تم الاختيار" : "اختيار الوجبة"}
                        </span>
                      )}
                    </div>
                    <img src={m.image} alt="" />
                  </>
                );
                return role === "guest" ? (
                  <button
                    key={m.name}
                    className={className}
                    disabled={!m.available || !r.open || m.pending}
                    aria-pressed={selectedMeal === m.name}
                    onClick={() => setSelectedMeal(m.name)}
                  >
                    {contents}
                  </button>
                ) : (
                  <article key={m.name} className={className}>
                    {contents}
                  </article>
                );
              })}
            </div>
          </div>
          <div className="dock">{cta}</div>
        </main>
      );
      break;
    }

    case "quantity":
      content = (
        <main className="screen flow">
          <TopBar title={restaurant.name} onBack={() => go("details")} />
          <div className="qty">
            <small>عدد الوجبات</small>
            <div className="stepper">
              <button onClick={() => setQty(Math.min(50, qty + 1))} aria-label="زيادة">
                <Plus size={22} />
              </button>
              <b>{ar(qty)}</b>
              <button
                onClick={() => setQty(Math.max(1, qty - 1))}
                aria-label="إنقاص"
                disabled={qty === 1}
              >
                <Minus size={22} />
              </button>
            </div>
            <div className="presets">
              {[1, 5, 10, 20].map((v) => (
                <button key={v} className={qty === v ? "on" : ""} onClick={() => setQty(v)}>
                  {ar(v)}
                </button>
              ))}
            </div>
          </div>
          <section className="summary">
            <div className="kv">
              <span>سعر الوجبة</span>
              <b>{jod(restaurant.price)}</b>
            </div>
            <div className="kv">
              <span>عدد الوجبات</span>
              <b>{ar(qty)}</b>
            </div>
            <div className="kv total">
              <span>الإجمالي</span>
              <b>{jod(qty * restaurant.price)}</b>
            </div>
          </section>
          <div className="dock">
            <Button onClick={() => go("payment")}>متابعة</Button>
          </div>
        </main>
      );
      break;

    case "payment":
      content = (
        <main className="screen flow">
          <TopBar onBack={() => go("quantity")} />
          <h1 className="display">ادفع للمطعم مباشرة</h1>
          <p className="lead">
            ادفع للمطعم مباشرة. بعد تأكيد الاستلام، امسح رمز المطعم لتسجيل العزومة.
          </p>
          <section className="amount">
            <small>المبلغ</small>
            <b>{jod(qty * restaurant.price)}</b>
            <span>
              {meals(qty)} · {restaurant.name}
            </span>
          </section>
          <ol className="steps">
            <li className="done">
              <i>
                <Check size={14} strokeWidth={3} />
              </i>
              <span>تحديد العزومة</span>
            </li>
            <li>
              <i>٢</i>
              <span>الدفع للمطعم</span>
            </li>
            <li>
              <i>٣</i>
              <span>مسح رمز التأكيد</span>
            </li>
          </ol>
          <button className="contact">
            <span>
              <small>هاتف المطعم</small>
              <b dir="ltr">{restaurant.phone}</b>
            </span>
            <Phone size={18} />
          </button>
          <div className="dock">
            <Button onClick={() => go("sponsorScan")}>
              <ScanLine size={18} />
              مسح رمز المطعم
            </Button>
          </div>
        </main>
      );
      break;

    case "sponsorScan":
      content = (
        <main className="scanner">
          {scan === "invalid" ? (
            <div className="result">
              <span className="result-mark bad">
                <X size={34} />
              </span>
              <h1>انتهت صلاحية الرمز</h1>
              <p>اطلب من المطعم تفعيل رمز جديد.</p>
              <div className="scan-actions">
                <Button variant="light" onClick={() => setScan("idle")}>
                  إعادة المسح
                </Button>
              </div>
            </div>
          ) : (
            <ScannerView
              title="امسح رمز المطعم"
              hint="وجّه الكاميرا نحو الرمز المعروض لدى المطعم."
              onClose={() => go("payment")}
              onValid={completeSponsorship}
              onInvalid={() => setScan("invalid")}
            />
          )}
        </main>
      );
      break;

    case "success": {
      const r = restaurants.find((x) => x.id === lastSponsor.restaurantId)!;
      content = (
        <main className="screen success">
          <span className="result-mark good">
            <Check size={34} strokeWidth={2.4} />
          </span>
          <h1 className="display">تمّت عزومتك</h1>
          <p className="lead">
            وفّرت {meals(lastSponsor.qty)} في {r.name}.
          </p>
          <section className="receipt">
            <div className="kv">
              <span>المطعم</span>
              <b>{r.name}</b>
            </div>
            <div className="kv">
              <span>عدد الوجبات</span>
              <b>{ar(lastSponsor.qty)}</b>
            </div>
            <div className="kv">
              <span>الإجمالي</span>
              <b>{jod(lastSponsor.qty * r.price)}</b>
            </div>
            <div className="kv">
              <span>التاريخ</span>
              <b>
                {new Date().toLocaleDateString("ar-JO", {
                  day: "numeric",
                  month: "long",
                  year: "numeric",
                })}
              </b>
            </div>
            <small className="ref" dir="ltr">
              EZ-18492
            </small>
          </section>
          <div className="dock">
            <Button onClick={() => go("discover")}>عزومة جديدة</Button>
            <Button variant="ghost" onClick={() => go("history")}>
              عزوماتي
            </Button>
          </div>
        </main>
      );
      break;
    }

    case "guestQr": {
      if (!guestQr) {
        content = (
          <main className="screen center-empty">
            <span className="empty-qr">
              <QrCode size={30} />
            </span>
            <h1>لا يوجد رمز حاليًا</h1>
            <p>اختر مطعمًا للحصول على رمز عزومتك.</p>
            <Button onClick={() => go("discover")}>استعرض المطاعم</Button>
          </main>
        );
        break;
      }
      const r = restaurants.find((x) => x.id === guestQr.restaurantId)!;
      const expired = guestQr.left === 0;
      content = (
        <main className="screen qr-screen">
          <TopBar title="رمز عزومتك" onBack={() => go("home")} />
          <p className="qr-place">{r.name}</p>
          <p className="qr-meal">{guestQr.meal}</p>
          <section className={`qr-card ${expired ? "expired" : ""}`}>
            <QR seed={guestQr.seed} size={232} />
            {expired && (
              <div className="qr-overlay">
                <b>انتهت صلاحية الرمز</b>
                <Button
                  onClick={() =>
                    allowance > 0 && inventory[r.id] > 0
                      ? setGuestQr({
                          ...guestQr,
                          left: DEMO_POLICY.qrSeconds,
                          seed: guestQr.seed + 11,
                        })
                      : setGuestQr(null)
                  }
                >
                  إصدار رمز جديد
                </Button>
              </div>
            )}
          </section>
          {!expired && (
            <div className="timer">
              <span>صالح لمدة</span>
              <b dir="ltr">
                {pad(Math.floor(guestQr.left / 60))}:{pad(guestQr.left % 60)}
              </b>
              <div className="timer-bar">
                <i style={{ width: `${(guestQr.left / DEMO_POLICY.qrSeconds) * 100}%` }} />
              </div>
            </div>
          )}
          <p className="qr-instruction">اعرض الرمز على موظف المطعم لاستلام وجبتك.</p>
          {!expired && (
            <button className="link-muted dark" onClick={redeemGuest}>
              محاكاة مسح المطعم للرمز
            </button>
          )}
        </main>
      );
      break;
    }

    case "redeemed": {
      const r = restaurants.find((x) => x.id === lastRedeem)!;
      content = (
        <main className="screen success">
          <span className="result-mark good">
            <Check size={34} strokeWidth={2.4} />
          </span>
          <h1 className="display">بالهناء والشفاء</h1>
          <p className="lead">استُلمت عزومتك في {r.name}.</p>
          <section className="receipt">
            <div className="kv">
              <span>الوجبة</span>
              <b>{lastMeal}</b>
            </div>
            <div className="kv">
              <span>المطعم</span>
              <b>{r.name}</b>
            </div>
            <div className="kv">
              <span>الوقت</span>
              <b>اليوم، ٧:١٥ م</b>
            </div>
            <div className="kv">
              <span>الرصيد المتبقي</span>
              <b>{allowanceLabel(allowance)}</b>
            </div>
          </section>
          <div className="dock">
            <Button onClick={() => go("home")}>الرئيسية</Button>
            <Button variant="ghost">شاركنا رأيك</Button>
          </div>
        </main>
      );
      break;
    }

    case "scanner":
      content = (
        <main className="scanner">
          {scan === "valid" ? (
            <div className="result">
              <span className="result-mark good">
                <Check size={34} strokeWidth={2.4} />
              </span>
              <h1>تم التحقق</h1>
              <p>قدّم الوجبة للمعزوم.</p>
              <div className="result-note">
                خُصمت وجبة واحدة من الرصيد · المتبقي {ar(inventory[1])}
              </div>
              <div className="scan-actions">
                <Button variant="light" onClick={() => go("home")}>
                  تم التقديم
                </Button>
              </div>
            </div>
          ) : scan === "invalid" ? (
            <div className="result">
              <span className="result-mark bad">
                <X size={34} />
              </span>
              <h1>رمز غير صالح</h1>
              <p>الرمز منتهي الصلاحية أو مستخدم من قبل. لا تقدّم الوجبة.</p>
              <div className="scan-actions">
                <Button variant="light" onClick={() => setScan("idle")}>
                  إعادة المسح
                </Button>
              </div>
            </div>
          ) : (
            <ScannerView
              title="مسح رمز المعزوم"
              hint="ضع الرمز داخل الإطار."
              onClose={() => go("home")}
              onValid={() => {
                if (inventory[1] === 0) return setScan("invalid");
                setInventory((inv) => ({ ...inv, 1: inv[1] - 1 }));
                setRestaurantLog((l) => [{ type: "out", q: 1, time: "الآن" }, ...l]);
                setScan("valid");
              }}
              onInvalid={() => setScan("invalid")}
            />
          )}
        </main>
      );
      break;

    case "confirm":
      content = (
        <main className="screen flow">
          <TopBar title="تأكيد عزومة" onBack={() => go("home")} />
          {confirmStage === "pending" && (
            <>
              <section className="amount">
                <small>المبلغ المستلم</small>
                <b>{jod(10)}</b>
                <span>
                  {meals(5)} × {jod(2)}
                </span>
              </section>
              <button className={`check-row ${paid ? "on" : ""}`} onClick={() => setPaid(!paid)}>
                <span className="box">{paid && <Check size={14} strokeWidth={3} />}</span>
                تأكدتُ من استلام المبلغ
              </button>
              <div className="dock">
                <Button
                  disabled={!paid}
                  onClick={() => {
                    setConfirmLeft(120);
                    setConfirmStage("qr");
                  }}
                >
                  تفعيل رمز التأكيد
                </Button>
              </div>
            </>
          )}
          {confirmStage === "qr" && (
            <>
              <p className="qr-place">اطلب من العازم مسح الرمز</p>
              <section className={`qr-card ${confirmLeft === 0 ? "expired" : ""}`}>
                <QR seed={41} size={232} />
                {confirmLeft === 0 && (
                  <div className="qr-overlay">
                    <b>انتهت صلاحية الرمز</b>
                    <Button onClick={() => setConfirmLeft(120)}>تفعيل رمز جديد</Button>
                  </div>
                )}
              </section>
              {confirmLeft > 0 && (
                <div className="timer">
                  <span>صالح لمدة</span>
                  <b dir="ltr">
                    {pad(Math.floor(confirmLeft / 60))}:{pad(confirmLeft % 60)}
                  </b>
                  <div className="timer-bar">
                    <i style={{ width: `${(confirmLeft / 120) * 100}%` }} />
                  </div>
                </div>
              )}
              <p className="qr-instruction">
                {meals(5)} · {jod(10)}
              </p>
              {confirmLeft > 0 && (
                <button
                  className="link-muted dark"
                  onClick={() => {
                    setInventory((inv) => ({ ...inv, 1: inv[1] + 5 }));
                    setRestaurantLog((l) => [{ type: "in", q: 5, time: "الآن" }, ...l]);
                    setConfirmStage("done");
                  }}
                >
                  محاكاة مسح العازم للرمز
                </button>
              )}
            </>
          )}
          {confirmStage === "done" && (
            <div className="success inline">
              <span className="result-mark good">
                <Check size={34} strokeWidth={2.4} />
              </span>
              <h1 className="display">سُجّلت العزومة</h1>
              <p className="lead">أُضيفت {meals(5)} إلى رصيدك.</p>
              <section className="receipt">
                <div className="kv">
                  <span>الرصيد الحالي</span>
                  <b>{meals(inventory[1])}</b>
                </div>
              </section>
              <div className="dock">
                <Button onClick={() => go("home")}>الرئيسية</Button>
              </div>
            </div>
          )}
        </main>
      );
      break;

    case "history":
      if (role === "sponsor") {
        const total = sponsorLog.reduce((s, x) => s + x.q, 0);
        const spent = sponsorLog.reduce(
          (s, x) => s + x.q * restaurants.find((r) => r.id === x.r)!.price,
          0,
        );
        content = (
          <main className="screen">
            <h1 className="display page-title">عزوماتي</h1>
            <section className="totals">
              <div>
                <b>{ar(total)}</b>
                <small>وجبة</small>
              </div>
              <span />
              <div>
                <b>{ar(spent, 2)}</b>
                <small>دينار</small>
              </div>
            </section>
            <div className="ledger">
              {sponsorLog.map((x, i) => {
                const r = restaurants.find((y) => y.id === x.r)!;
                return (
                  <div key={i}>
                    <img src={r.image} alt="" />
                    <span>
                      <b>{r.name}</b>
                      <small>
                        {meals(x.q)} · {jod(x.q * r.price)}
                      </small>
                    </span>
                    <time>{x.date}</time>
                  </div>
                );
              })}
            </div>
          </main>
        );
      } else {
        content = (
          <main className="screen">
            <h1 className="display page-title">السجل</h1>
            <section className="totals">
              <div>
                <b>{ar(inventory[1])}</b>
                <small>الرصيد</small>
              </div>
              <span />
              <div>
                <b>
                  {ar(restaurantLog.filter((x) => x.type === "in").reduce((s, x) => s + x.q, 0))}
                </b>
                <small>استُلمت</small>
              </div>
              <span />
              <div>
                <b>{ar(restaurantLog.filter((x) => x.type === "out").length)}</b>
                <small>قُدّمت</small>
              </div>
            </section>
            <div className="ledger">
              {restaurantLog.map((x, i) => (
                <div key={i}>
                  <span>
                    <b>{x.type === "in" ? "عزومة جديدة" : "وجبة مقدَّمة"}</b>
                    <small>اليوم · {x.time}</small>
                  </span>
                  <em className={x.type}>
                    {x.type === "in" ? "+" : "−"}
                    {ar(x.q)}
                  </em>
                </div>
              ))}
            </div>
          </main>
        );
      }
      break;

    case "menu":
      content = (
        <main className="screen">
          <TopBar title="قائمة الوجبات" onBack={() => go("profile")} />
          <div className="price-line">
            <span>سعر الوجبة</span>
            <b>{jod(2)}</b>
          </div>
          <div className="manage">
            {ownMenu.map((m, i) => (
              <div key={m.name + i} className="manage-item">
                <img src={m.image} alt="" />
                <span>
                  <b>{m.name}</b>
                  <small className={m.pending ? "pending" : ""}>
                    {m.pending ? "قيد مراجعة عزوتي" : m.available ? "متاحة" : "غير متاحة"}
                  </small>
                </span>
                <button
                  className={`switch ${m.available ? "on" : ""}`}
                  role="switch"
                  aria-label={`توفّر ${m.name}`}
                  aria-checked={m.available}
                  disabled={m.pending}
                  onClick={() =>
                    setOwnMenu((menu) =>
                      menu.map((x, j) => (j === i ? { ...x, available: !x.available } : x)),
                    )
                  }
                />
              </div>
            ))}
          </div>
          <Button
            variant="outline"
            onClick={() =>
              setOwnMenu((menu) => [
                ...menu,
                {
                  name: "مقلوبة دجاج",
                  desc: "",
                  image: IMG.chicken,
                  available: false,
                  pending: true,
                },
              ])
            }
          >
            <Plus size={18} />
            اقتراح وجبة
          </Button>
        </main>
      );
      break;

    case "profile":
      content = (
        <main className="screen">
          <div className="profile-head">
            <span className="avatar">
              {role === "restaurant" ? <Store size={26} /> : role === "sponsor" ? "م" : "س"}
            </span>
            <div>
              <h1>
                {role === "restaurant"
                  ? "دار عزوتي"
                  : role === "sponsor"
                    ? "محمد الخطيب"
                    : "سارة أحمد"}
              </h1>
              <p dir="ltr">+962 79 123 4567</p>
            </div>
          </div>
          {role === "guest" && (
            <>
              <h2 className="block-title">العزومات السابقة</h2>
              <div className="ledger">
                {guestLog.map((x, i) => {
                  const r = restaurants.find((y) => y.id === x.r)!;
                  return (
                    <div key={i}>
                      <img src={r.image} alt="" />
                      <span>
                        <b>{r.name}</b>
                        <small>
                          {x.meal} · {x.time}
                        </small>
                      </span>
                      <time>{x.date}</time>
                    </div>
                  );
                })}
              </div>
            </>
          )}
          <div className="list-group">
            {role === "restaurant" && (
              <button onClick={() => go("menu")}>
                <UtensilsCrossed size={19} />
                <b>قائمة الوجبات</b>
                <ChevronLeft size={18} />
              </button>
            )}
            <button>
              {role === "restaurant" ? <Store size={19} /> : <UserRound size={19} />}
              <b>{role === "restaurant" ? "بيانات المطعم" : "البيانات الشخصية"}</b>
              <ChevronLeft size={18} />
            </button>
            <button>
              <ShieldCheck size={19} />
              <b>الخصوصية</b>
              <ChevronLeft size={18} />
            </button>
            <button>
              <Globe size={19} />
              <b>اللغة</b>
              <em>العربية</em>
              <ChevronLeft size={18} />
            </button>
            <button>
              <CircleHelp size={19} />
              <b>المساعدة والدعم</b>
              <ChevronLeft size={18} />
            </button>
          </div>
          <button className="logout" onClick={() => go("roles")}>
            <LogOut size={17} />
            تسجيل الخروج
          </button>
        </main>
      );
      break;
  }

  const tabs: [Screen, typeof Home, string][] =
    role === "sponsor"
      ? [
          ["home", Home, "الرئيسية"],
          ["discover", MapIcon, "المطاعم"],
          ["history", History, "عزوماتي"],
          ["profile", UserRound, "حسابي"],
        ]
      : role === "guest"
        ? [
            ["home", Home, "الرئيسية"],
            ["discover", MapIcon, "الخريطة"],
            ["guestQr", QrCode, "رمزي"],
            ["profile", UserRound, "حسابي"],
          ]
        : [
            ["home", Home, "الرئيسية"],
            ["scanner", ScanLine, "المسح"],
            ["history", History, "السجل"],
            ["profile", Settings, "الإعدادات"],
          ];

  const showNav =
    (tabs.some(([s]) => s === screen) && !(screen === "scanner" && scan !== "idle")) ||
    screen === "menu";
  const darkChrome =
    screen === "scanner" ||
    screen === "sponsorScan" ||
    screen === "details" ||
    screen === "onboarding";

  return (
    <div className="stage" dir="rtl">
      <div className="device">
        <div className={`status ${darkChrome ? "light" : ""}`} dir="ltr">
          <b>9:41</b>
          <span className="prototype-label">نموذج تجريبي</span>
          <span className="status-icons">
            <i className="s-signal" />
            <i className="s-battery" />
          </span>
        </div>
        <div className="viewport">
          {content}
          {notice && (
            <Sheet onClose={() => setNotice(null)}>
              <h2 className="sheet-title">تعذّر إتمام العملية</h2>
              <p className="sheet-text">{notice}</p>
              <Button onClick={() => setNotice(null)}>حسنًا</Button>
            </Sheet>
          )}
        </div>
        {showNav && (
          <nav className={`tabbar ${screen === "scanner" ? "dark" : ""}`}>
            {tabs.map(([s, Icon, label]) => (
              <button
                key={s}
                aria-current={screen === s ? "page" : undefined}
                className={screen === s || (screen === "menu" && s === "profile") ? "on" : ""}
                onClick={() => go(s)}
              >
                <Icon size={22} />
                <span>{label}</span>
              </button>
            ))}
          </nav>
        )}
      </div>
      <aside className="side">
        <Logo size="md" />
        <h2>
          كلُّنا عازمون،
          <br />
          وكلُّنا معزومون
        </h2>
        <p>نموذج تفاعلي · البيانات توضيحية</p>
        <div className="jump">
          <small>الانتقال السريع</small>
          <button onClick={() => enterAs("sponsor")}>عازم</button>
          <button onClick={() => enterAs("guest")}>معزوم</button>
          <button onClick={() => enterAs("restaurant")}>مطعم</button>
          <button
            onClick={() => {
              setStep(0);
              setScreen("splash");
            }}
          >
            البداية
          </button>
        </div>
      </aside>
    </div>
  );
}
