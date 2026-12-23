# Mobile App Design System

The design system for our phone app, **شرح متون طالب العلم** (Sharh Mutun): Expo / React Native, iOS and Android, Arabic first with English as a second language.

**Source:** the Sharh Mutun Design System in Claude, which was taken from the app's `sharahMotoon` project (`src/constants/theme.ts`, `src/components`, `src/screens`). The app code itself was not available when this file was written, so check values against `theme.ts` before a release.

HaramApp on a phone browser follows the web system instead. See [HaramApp on Phones](#12-haramapp-on-phones).

## Core Rules

1. **Arabic, right to left.** Identity (title, avatar, icon) on the right, actions on the left.
2. **Green is the brand, gold is honor.** Gold is for certificates, ijazat, streaks, the active onboarding dot and title underlines.
3. **White cards with soft shadows and no border.** Borders are for inputs and dividers.
4. **Flat backgrounds.** The only gradient is green, for banners, heroes and medallions.
5. **Ionicons only.** Outline when idle, filled when active. No emoji.
6. **Touch feedback is opacity,** not a color change.

## 1. How It Differs from HaramApp Web

| | Mobile app | HaramApp web |
|---|---|---|
| Primary | `#1B5E20`, fixed | `#315b4d` / `#315971`, changes by halaqa |
| Gold | `#F9A825` | `#b18f5d` |
| Font | Cairo, with Tajawal and Amiri | Almarai |
| Icons | Ionicons | Tabler Icons |
| Depth | Soft shadows | Borders only |
| Card padding | 16px | 24px |
| Card / button radius | 12px / 8px | 12px / 8px |

Do not mix tokens between the two.

## 2. Colors

### Brand

| Token | Hex | Use |
|---|---|---|
| `primary` | `#1B5E20` | Brand green: buttons, headings, active states |
| `primaryDark` | `#003300` | Gradient end, deepest green |
| `primaryLight` / `secondary` | `#2E7D32` | Secondary button, avatar ring |
| `secondaryLight` | `#4CAF50` | Light green |
| Green tint | `#E8F1E9` | Icon chips, active tab pill, category badge |
| `accent` | `#F9A825` | Gold: certificates, ijazat, streaks |
| Gold tint | `#FEF3D8` | Streak badge background |

### Status

| Token | Hex | Use | Soft badge background |
|---|---|---|---|
| `success` | `#388E3C` | Completion, «متابعة الدورة» | `#E3F1E4` |
| `warning` | `#FFA000` | Star ratings, streak flame | `#FFF3DC` (text `#B26A00`) |
| `error` | `#D32F2F` | Validation, logout, tab badge | `#FBE3E3` |
| `info` | `#1976D2` | Information, support | `#E3EEFB` |

### Surfaces, Text and Lines

| Token | Hex | Use |
|---|---|---|
| `background` | `#FAFAFA` | Screen background |
| `surface` | `#FFFFFF` | Cards, headers, sheets, tab bar |
| `surfaceLight` | `#F5F5F5` | Disabled fields, subtle fills |
| `text` | `#212121` | Body and titles |
| `textSecondary` | `#616161` | Labels, captions, meta |
| `textDisabled` | `#9E9E9E` | Disabled labels |
| `textHint` | `#BDBDBD` | Placeholders |
| `border` | `#E0E0E0` | Input borders, progress track |
| `divider` | `#EEEEEE` | Hairlines between rows |
| `overlay` | `rgba(0,0,0,0.5)` | Modal scrim, buttons over images |
| `overlayLight` | `rgba(0,0,0,0.3)` | Image scrim |

### Gradients

| Name | Value | Use |
|---|---|---|
| Green | `135deg, #1B5E20 → #003300` | Promo banner, profile header, medallions |
| Soft green | `135deg, #2E7D32 → #003300` | Course hero, thumbnail placeholder |

### Dark Theme

Only three values are defined: background `#121212`, surface `#1E1E1E`, text `#FFFFFF`. The app uses them sparingly, so a full dark theme still needs to be designed.

## 3. Typography

| Role | Font |
|---|---|
| Headings and body | Cairo |
| Captions, numerals, dense UI | Tajawal |
| Quoted متون | Amiri |

The app names these fonts but does not bundle them, so a phone currently shows its system font. Bundle them with `expo-font` to get the intended look.

| Token | Size | Use |
|---|---|---|
| `xs` | 12 | Captions, badges |
| `sm` | 14 | Labels, meta |
| `base` | 16 | Body, buttons, card titles |
| `lg` | 18 | Section titles, stat values |
| `xl` | 20 | Screen titles, greeting |
| `2xl` | 24 | Login title |
| `3xl` | 30 | Large display |
| `4xl` | 36 | Largest display |

| Style | Weight | Line height |
|---|---|---|
| Screen title (20) | 700 | 1.2 |
| Section title (18) | 700 | 1.3 |
| Card title (16) | 600 | 1.4 |
| Body (16) | 400 | 1.8 |
| Meta (14) and caption (12) | 400 | 1.5 |

## 4. Spacing and Sizes

| Token | Value | Use |
|---|---|---|
| `xs` | 4 | Inner gaps |
| `sm` | 8 | Icon and label gaps |
| `md` | 16 | Base unit, card padding |
| `lg` | 24 | Screen and section padding |
| `xl` | 32 | Between major sections |
| `2xl` | 40 | Large gaps |
| `3xl` | 48 | Largest gaps |

| Element | Size |
|---|---|
| Button | 50 high (small 40, large 54) |
| Input | 56 high |
| Search bar | 46–48 high |
| Tab bar | 64 high |
| Minimum touch target | 44 |
| Avatar | 48 in headers, 96–100 on Profile |

## 5. Radius

| Token | Value | Use |
|---|---|---|
| `sm` | 4 | Small details |
| `md` | 8 | Buttons, inputs |
| `lg` | 12 | Cards, search bar |
| `xl` | 16 | Hero cards, form cards, sheets |
| `full` | 9999 | Pills, badges, avatars |

## 6. Shadows

| Token | Web value | Use |
|---|---|---|
| `sm` | `0 1px 2px rgba(0,0,0,0.10)` | Stat cards, list cards |
| `md` | `0 2px 6px rgba(0,0,0,0.12)` | Course cards, form cards |
| `lg` | `0 4px 14px rgba(0,0,0,0.15)` | Tab bar, sticky footer |

On Android use `elevation`; on iOS use the `shadow*` properties.

## 7. Motion

| Interaction | Behavior |
|---|---|
| Press | Opacity 0.7–0.85 |
| Active tab icon | Scale 1 → 1.2 → 1 in 150ms |
| Tab color and pill | 250ms ease |
| Progress bar, page and image fades | About 300ms |
| Onboarding dots | Spring width change |

No looping decoration and no bouncing buttons.

## 8. Halaqat Pattern (نمط الحلقات)

A repeating pattern of interlocking circles, tiled at 120 × 120. Keep it faint and always behind the content.

| Variant | Use |
|---|---|
| `halaqat-dark` (white lines) | Over green banners and heroes |
| `halaqat-light` (green lines) | Welcome and login backgrounds |
| `halaqat-gold` | Honor moments such as certificates |
| `halaqat-strong` | Large decorative areas |

Place it in its own layer above the gradient. Thin concentric rings around the logo or course icon repeat the same idea.

## 9. Icons and Logo

- **Library:** Ionicons, through `@expo/vector-icons`.
- **Colors:** gray when idle, green when active, amber for ratings and streaks.
- **Sizes:** 24 in tabs, 22 in list chips, 20 in inputs.
- **Common icons:** `school`, `book`, `search-outline`, `person-outline`, `star`, `flame`, `trophy`, `ribbon-outline`, `download-outline`, `headset-outline`, `chatbubbles-outline`, `settings-outline`, `share-social-outline`.
- **Logo:** no final logo exists yet. Use the green wordmark «شرح متون طالب العلم», with the `school` icon in a round medallion where a mark is needed.

## 10. Components

### Button

Height 50, radius 8, horizontal padding 32, bold 16 text, 2px border.

| Variant | Fill | Text |
|---|---|---|
| Primary | `#1B5E20`, small shadow | White |
| Secondary | `#2E7D32` | White |
| Outline | None, 2px green border | Green |
| Ghost | None | Green |
| Disabled | `#E0E0E0` | `#9E9E9E` |

While loading, a spinner replaces the label and the button is disabled.

### Text Field

- Label above the field: 14, `#616161`.
- Field: 56 high, radius 8, padding 16, background `#FAFAFA`, 1px `#E0E0E0` border, text aligned right.
- Focus: 2px green border.
- Error: red border and label, with a full sentence below in red 14.
- Disabled: background `#F5F5F5`.

### Card

White, radius 12, padding 16, small shadow, no border. Form and hero cards use radius 16 and the medium shadow.

### Badge

Pill, padding 4 × 12, bold 12 text on a soft tint. Tones: primary, accent (gold), success, warning, error, info, neutral. A solid version uses white text.

### Course Card

| Variant | Layout | Use |
|---|---|---|
| Default | 140 image on top, then category, title, rating, enrollment | Suggested courses, search |
| Horizontal | 100 × 100 image beside the text | «دوراتي», «واصل التعلم» |
| Compact | 140 wide, 80 image, title only | Carousels |

- Titles stay on one line and truncate.
- Enrolled courses add the progress bar.
- With no image, show a white `book` icon on the soft green gradient.

### Stats Row

White card with three stats (دورات، شهادات، إجازات). The value is bold green 18, the label gray 12, with a 1 × 30 divider between them.

### Section Header

Bold 18 title on the right; «عرض الكل» in bold green 14 on the left.

### Progress Bar

6 high, pill shape, green on `#E0E0E0`, filling from the right. The optional percentage is green 12, weight 600.

### Star Rating

Amber `#FFA000` stars, size 14, with half stars, then the value and the review count in brackets.

### Avatar

Circle. With no photo, show the first letter in green on the green tint. An optional `#2E7D32` ring is 2px, or 3px from size 80. The edit button is a 32 green circle with a white border.

### List Item

A 40 round icon chip (icon color at 12%) on the right, a 16 title of weight 600 with an optional 12 subtitle, and a `chevron-back` on the left. Dividers go between rows, not after the last one.

### Tab Bar

| Tab | Idle icon | Active icon |
|---|---|---|
| الرئيسية | `home-outline` | `home` |
| دوراتي | `book-outline` | `book` |
| البحث | `search-outline` | `search` |
| حسابي | `person-outline` | `person` |

- White, 1px top border, large shadow.
- Active: green filled icon in a 48 × 32 tinted pill, bold green 11 label.
- Idle: gray outline icon and label.
- Notification badge: red, 18 high, white border, «99+» at most.
- Hidden on Course Details.

## 11. Screens

| Screen | Structure, top to bottom |
|---|---|
| Welcome | Skip, ringed medallion, green title, gold underline, sheikh's name, short description, «تسجيل الدخول», «حساب جديد», «تصفح كضيف», dots |
| Login | Back, 80 medallion, title, gold underline, form card (radius 16), register link |
| Home | Greeting with avatar, search, 150 green banner, stats row, «واصل التعلم», «دورات مقترحة» |
| Courses | Title, then horizontal course cards with progress |
| Search | Title and search field, then a two-column grid |
| Course Details | 220 hero, sheet overlapping it by 20 with radius 16, category, title, rating, instructor, description, reviews, sticky button |
| Profile | Green header, avatar over its edge, stats, menu card, logout in red, version number |

The Course Details button reads «سجل في الدورة» in green before enrolling, and «متابعة الدورة» in success green after.

### Writing Style

- Clear, respectful Modern Standard Arabic that speaks to the student directly: «واصل رحلة طلب العلم».
- Short button labels: «تسجيل الدخول»، «عرض الكل».
- Errors are full, polite sentences: «كلمة المرور يجب أن تكون 6 أحرف على الأقل».
- Use the sheikh's full title: «فضيلة الشيخ د. عبد المحسن بن محمد القاسم».
- Prefer Arabic-Indic digits in display text.

## 12. HaramApp on Phones

HaramApp is a web app, so its phone layout uses the web tokens: Almarai, Tabler Icons, borders and the runtime primary color. Only the layout changes.

| Part | Phone and tablet behavior |
|---|---|
| Bottom navigation | Up to 1365.98px wide, 76px high, 5 slots with الرئيسية in the center, or 3 slots for roles with fewer pages |
| Active nav item | White icon in a primary pill, primary label |
| Page bottom padding | 84px, so the bar never covers content |
| Tables | Become cards below 768px |
| Attendance days | 5 columns on tablet, 3 below 577px |
| Attendance buttons | 4 in one row, icon above label |
| Evaluation columns | One column up to 768px |
| Summary blocks | Collapsible below 992px |
| Side padding | 16px |
| Touch targets | At least 48 × 48px |
| Floating buttons | Hide on scroll down and while the menu is open |

The CSS for each is in `HARAM_DESIGN_SYSTEM.md`, sections 28, 41, 62 and 64.

## 13. Theme File for React Native

```ts
export const Colors = {
  primary: '#1B5E20',
  primaryDark: '#003300',
  primaryLight: '#2E7D32',
  primaryTint: '#E8F1E9',
  secondary: '#2E7D32',
  secondaryLight: '#4CAF50',
  accent: '#F9A825',
  accentTint: '#FEF3D8',
  success: '#388E3C',
  warning: '#FFA000',
  error: '#D32F2F',
  info: '#1976D2',
  background: '#FAFAFA',
  surface: '#FFFFFF',
  surfaceLight: '#F5F5F5',
  text: '#212121',
  textSecondary: '#616161',
  textDisabled: '#9E9E9E',
  textHint: '#BDBDBD',
  border: '#E0E0E0',
  divider: '#EEEEEE',
  overlay: 'rgba(0,0,0,0.5)',
  overlayLight: 'rgba(0,0,0,0.3)',
};

export const Spacing = { xs: 4, sm: 8, md: 16, lg: 24, xl: 32, '2xl': 40, '3xl': 48 };
export const BorderRadius = { none: 0, sm: 4, md: 8, lg: 12, xl: 16, full: 9999 };
export const FontSize = { xs: 12, sm: 14, base: 16, lg: 18, xl: 20, '2xl': 24, '3xl': 30, '4xl': 36 };
```

This is a summary of the documented tokens, not a copy of the app's `theme.ts`. Key names there may differ.

## 14. Open Items

- Final logo and app icon.
- Bundled Cairo, Tajawal and Amiri font files.
- A complete dark theme.
