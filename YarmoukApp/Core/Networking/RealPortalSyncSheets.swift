import SwiftUI
import WebKit

// MARK: - REAL Live Authenticated Portal Sync Sheets
// 1. SISRealSessionSheet       -> Real Oracle APEX login (`sis.yu.edu.jo/ords/r/sis/sis/login`) + Real SMS OTP + Live DOM Data Extractor
// 2. ELearningRealSessionSheet -> Real Microsoft 365 OIDC Moodle login (`elearning.yu.edu.jo/auth/oidc/`) + Official Moodle AJAX JSON API (`M.cfg.sesskey`)
// Zero fake login, zero invented names, zero mock courses, zero third-party middleman servers!

struct SISExtractedPayload: Codable {
    var pageURL: String = ""
    var studentID: String?
    var fullName: String?
    var faculty: String?
    var major: String?
    var studyPlan: String?
    var advisor: String?
    var admissionType: String?
    var sponsor: String?
    var gpa: Double?
    var completedHours: Int?
    var remainingHours: Int?
    var registeredHours: Int?
    var standing: String?
    var tableRows: [[String: String]] = []
    var rawMenuLinks: [[String: String]] = []
}

struct SISRealSessionSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var statusText: String = "سجّل دخولك بحسابك الجامعي على نظام SIS الرسمي"
    @State private var isLoading: Bool = true
    @State private var isLoggedInToSIS: Bool = false
    @State private var syncCounter: Int = 0
    @State private var triggerExtractNow: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Status Strip
                HStack(spacing: 8) {
                    Image(systemName: isLoggedInToSIS ? "checkmark.circle.fill" : "lock.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(isLoggedInToSIS ? YUTheme.Colors.emeraldText : YUTheme.Colors.textSecondary)
                    Text(statusText)
                        .font(YUTheme.Typography.captionSmall)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                        .lineLimit(2)
                    Spacer()
                    if isLoading {
                        ProgressView().scaleEffect(0.8)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(isLoggedInToSIS ? YUTheme.Colors.emeraldSoft : YUTheme.Colors.card)

                Divider().overlay(YUTheme.Colors.separator)

                SISWebViewHost(
                    url: AppEnvironmentConfig.Endpoints.sisLogin,
                    isLoading: $isLoading,
                    isLoggedIn: $isLoggedInToSIS,
                    triggerExtract: $triggerExtractNow,
                    onExtracted: { payload in
                        syncCounter += 1
                        appState.ingestRealSISPayload(payload)
                        statusText = "تم سحب البيانات الحقيقية من هذه الصفحة (\(syncCounter))"
                        YUHaptics.success()
                    },
                    onStatus: { msg in
                        statusText = msg
                    }
                )
                .ignoresSafeArea(edges: .bottom)

                if isLoggedInToSIS {
                    HStack(spacing: 10) {
                        Button {
                            YUHaptics.light()
                            triggerExtractNow = true
                        } label: {
                            Label("سحب بيانات هذه الصفحة", systemImage: "arrow.down.circle.fill")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(YUTheme.Colors.primaryEmerald, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Button {
                            dismiss()
                        } label: {
                            Text("تم")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(YUTheme.Colors.card)
                }
            }
            .background(YUTheme.Colors.canvas)
            .navigationTitle("تسجيل الدخول · SIS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}

private struct SISWebViewHost: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    @Binding var isLoggedIn: Bool
    @Binding var triggerExtract: Bool
    let onExtracted: (SISExtractedPayload) -> Void
    let onStatus: (String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if triggerExtract {
            DispatchQueue.main.async { triggerExtract = false }
            context.coordinator.extractCurrentPage(uiView)
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        let parent: SISWebViewHost
        private var autoCrawledPages = Set<String>()

        init(_ parent: SISWebViewHost) { self.parent = parent }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            guard let currentURL = webView.url?.absoluteString else { return }
            let lower = currentURL.lowercased()

            // Only treat as authenticated AFTER leaving `/login` on `sis.yu.edu.jo`
            let authenticated = lower.contains("sis.yu.edu.jo")
                && !lower.contains("/login")
                && !lower.contains("step-1")
                && lower.contains("/ords/")

            if authenticated {
                parent.isLoggedIn = true
                parent.onStatus("متصل بنظام SIS — جارٍ قراءة بياناتك...")
                extractCurrentPage(webView)
            } else {
                parent.onStatus("أدخل رقمك الجامعي وكلمة المرور (أو رمز SMS إن طُلب)")
            }
        }

        func extractCurrentPage(_ webView: WKWebView) {
            let js = #"""
            (function() {
              const txt = (el) => (el ? (el.innerText || el.textContent || "").replace(/\s+/g, " ").trim() : "");
              const bodyText = document.body ? document.body.innerText : "";
              const out = { pageURL: location.href, tableRows: [], rawMenuLinks: [] };

              // Student ID pattern (9-11 digits starting with 20xx or 19xx)
              const idMatch = bodyText.match(/\b(19|20)\d{7,9}\b/);
              if (idMatch) out.studentID = idMatch[0];

              // Oracle APEX header user name
              const userEls = document.querySelectorAll('.t-NavigationBar-menu .a-Button-label, .t-Header-navBar .a-Button-label, .apex-user-name, [id*="USER"], [id*="STUDENT_NAME"], [id*="NAME_DISPLAY"]');
              for (const el of userEls) {
                const v = txt(el);
                if (v.length >= 4 && v.length <= 60 && /[\u0600-\u06FF]/.test(v) && !/(خروج|تسجيل|القائمة|الرئيسية)/.test(v)) {
                  out.fullName = v; break;
                }
              }

              // Label/Value key extraction (APEX display items & definition lists)
              const extractPair = (label, val) => {
                if (!val || val.length > 90) return;
                if (/المعدل\s*التراكمي|cumulative|gpa/i.test(label)) {
                  const m = val.match(/\d{2,3}(?:\.\d{1,2})?/); if (m) out.gpa = parseFloat(m[0]);
                } else if (/الساعات\s*(المجتازة|المنجزة|المقطوعة)|completed/i.test(label)) {
                  const m = val.match(/\d{1,3}/); if (m) out.completedHours = parseInt(m[0], 10);
                } else if (/المتبقية|remaining/i.test(label)) {
                  const m = val.match(/\d{1,3}/); if (m) out.remainingHours = parseInt(m[0], 10);
                } else if (/المسجلة|registered/i.test(label)) {
                  const m = val.match(/\d{1,2}/); if (m) out.registeredHours = parseInt(m[0], 10);
                } else if (/الكلية|faculty/i.test(label)) out.faculty = val;
                else if (/التخصص|major/i.test(label)) out.major = val;
                else if (/المرشد|advisor/i.test(label)) out.advisor = val;
                else if (/الخطة|plan/i.test(label)) out.studyPlan = val;
                else if (/القبول|admission/i.test(label)) out.admissionType = val;
                else if (/الإنفاق|sponsor/i.test(label)) out.sponsor = val;
                else if (/التقدير|standing/i.test(label)) out.standing = val;
                else if (/اسم الطالب|الاسم الكامل|full name/i.test(label) && !out.fullName) out.fullName = val;
                else if (/الرقم الجامعي|student\s*id/i.test(label) && /^\d{6,12}$/.test(val)) out.studentID = val;
              };

              document.querySelectorAll('.t-Form-fieldContainer').forEach(c => {
                const l = txt(c.querySelector('label, .t-Form-label'));
                const v = txt(c.querySelector('.display_only, .apex-item-display-only, span'));
                extractPair(l, v);
              });
              document.querySelectorAll('tr').forEach(tr => {
                const cells = Array.from(tr.querySelectorAll('th, td')).map(txt);
                if (cells.length === 2) extractPair(cells[0], cells[1]);
              });

              // Extract structured report tables (schedule / courses / grades / transcript / exams / fees)
              document.querySelectorAll('table').forEach(tbl => {
                const headerCells = Array.from(tbl.querySelectorAll('thead th, tr:first-child th')).map(txt);
                if (headerCells.length < 2) return;
                const bodyRows = Array.from(tbl.querySelectorAll('tbody tr'));
                bodyRows.forEach(tr => {
                  const tds = Array.from(tr.querySelectorAll('td')).map(txt);
                  if (tds.length < 2) return;
                  const rowObj = {};
                  headerCells.forEach((h, i) => { if (h && tds[i] !== undefined) rowObj[h] = tds[i]; });
                  if (Object.keys(rowObj).length >= 2) out.tableRows.push(rowObj);
                });
              });

              // Capture navigation links so user can jump straight to Schedule / Grades / Transcript
              document.querySelectorAll('a[href*="/ords/"]').forEach(a => {
                const label = txt(a);
                if (label.length >= 2 && label.length <= 50 && /(جدول|مواد|مسجل|علام|سجل|مالي|ذم|امتحان|بيانات|معلومات)/.test(label)) {
                  out.rawMenuLinks.push({ label, href: a.href });
                }
              });

              return JSON.stringify(out);
            })();
            """#

            webView.evaluateJavaScript(js) { result, _ in
                guard let jsonStr = result as? String,
                      let data = jsonStr.data(using: .utf8),
                      let payload = try? JSONDecoder().decode(SISExtractedPayload.self, from: data) else {
                    return
                }
                DispatchQueue.main.async {
                    self.parent.onExtracted(payload)
                }
            }
        }
    }
}

// MARK: - REAL Live eLearning / Moodle OIDC Sign-In + Authenticated Moodle AJAX API Sync
struct ELearningExtractedCourse: Codable {
    let id: Int
    let fullname: String
    let shortname: String
    let viewurl: String?
    let coursecategory: String?
}

struct ELearningExtractedEvent: Codable {
    let id: Int
    let name: String
    let description: String?
    let timesort: Int?
    let courseName: String?
    let courseCode: String?
    let url: String?
}

struct ELearningExtractedNotif: Codable {
    let id: Int
    let subject: String?
    let text: String?
    let timecreated: Int?
    let read: Bool?
}

struct ELearningExtractedPayload: Codable {
    var studentFullName: String?
    var studentEmail: String?
    var courses: [ELearningExtractedCourse] = []
    var events: [ELearningExtractedEvent] = []
    var notifications: [ELearningExtractedNotif] = []
}

struct ELearningRealSessionSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var statusText: String = "سجّل دخولك ببريدك الجامعي (Microsoft 365)"
    @State private var isLoading: Bool = true
    @State private var didSync: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: didSync ? "checkmark.circle.fill" : "lock.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(didSync ? YUTheme.Colors.emeraldText : YUTheme.Colors.textSecondary)
                    Text(statusText)
                        .font(YUTheme.Typography.captionSmall)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                        .lineLimit(2)
                    Spacer()
                    if isLoading {
                        ProgressView().scaleEffect(0.8)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(didSync ? YUTheme.Colors.emeraldSoft : YUTheme.Colors.card)

                Divider().overlay(YUTheme.Colors.separator)

                ELearningWebViewHost(
                    url: AppEnvironmentConfig.Endpoints.eLearningOIDC,
                    isLoading: $isLoading,
                    onStatus: { statusText = $0 },
                    onSynced: { payload in
                        didSync = true
                        appState.ingestRealELearningPayload(payload)
                        statusText = "تم سحب \(payload.courses.count) مواد حقيقية من الايليرنينغ"
                        YUHaptics.success()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                            dismiss()
                        }
                    }
                )
                .ignoresSafeArea(edges: .bottom)
            }
            .background(YUTheme.Colors.canvas)
            .navigationTitle("الايليرنينغ · Microsoft 365")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}

private struct ELearningWebViewHost: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    let onStatus: (String) -> Void
    let onSynced: (ELearningExtractedPayload) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        let parent: ELearningWebViewHost
        private var syncedOnce = false

        init(_ parent: ELearningWebViewHost) { self.parent = parent }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            guard let currentURL = webView.url?.absoluteString else { return }
            let lower = currentURL.lowercased()

            // Authenticated Moodle page (left /login and /auth/oidc and microsoftonline)
            let isMoodleHome = lower.contains("elearning.yu.edu.jo")
                && !lower.contains("/login/")
                && !lower.contains("/auth/")
                && !lower.contains("microsoftonline")

            if isMoodleHome && !syncedOnce {
                syncedOnce = true
                parent.onStatus("تم الدخول — جارٍ سحب موادك وواجباتك من الايليرنينغ...")
                fetchViaMoodleAJAX(webView)
            }
        }

        private func fetchViaMoodleAJAX(_ webView: WKWebView) {
            let js = #"""
            return await (async function() {
              const out = { courses: [], events: [], notifications: [] };
              const userEl = document.querySelector('.usertext, .usermenu .userbutton, [data-title*="profile"], .avatars + span, .logininfo a[href*="user/profile"]');
              if (userEl) {
                const raw = (userEl.innerText || userEl.textContent || "").replace(/\s+/g, " ").trim();
                if (raw.length >= 2 && raw.length <= 70) out.studentFullName = raw;
              }
              const sesskey = (window.M && M.cfg && M.cfg.sesskey) ? M.cfg.sesskey : null;
              if (!sesskey) return JSON.stringify(out);

              const callWS = async (methodname, args) => {
                const res = await fetch('/lib/ajax/service.php?sesskey=' + encodeURIComponent(sesskey) + '&info=' + encodeURIComponent(methodname), {
                  method: 'POST',
                  credentials: 'include',
                  headers: { 'Content-Type': 'application/json' },
                  body: JSON.stringify([{ index: 0, methodname, args }])
                });
                const arr = await res.json();
                return (arr && arr[0] && !arr[0].error) ? arr[0].data : null;
              };

              try {
                const cRes = await callWS('core_course_get_enrolled_courses_by_timeline_classification', {
                  offset: 0, limit: 30, classification: 'inprogress', sort: 'fullname'
                });
                const list = (cRes && cRes.courses) ? cRes.courses : [];
                out.courses = list.map(c => ({
                  id: c.id,
                  fullname: c.fullname || c.shortname || '',
                  shortname: c.shortname || '',
                  viewurl: c.viewurl || ('https://elearning.yu.edu.jo/course/view.php?id=' + c.id),
                  coursecategory: c.coursecategory || ''
                }));
              } catch(e) {}

              try {
                const evRes = await callWS('core_calendar_get_action_events_by_timesort', {
                  limitnum: 20, timesortfrom: Math.floor(Date.now() / 1000) - 86400
                });
                const evs = (evRes && evRes.events) ? evRes.events : [];
                out.events = evs.map(e => ({
                  id: e.id,
                  name: e.name || '',
                  description: (e.description || '').replace(/<[^>]+>/g, '').slice(0, 300),
                  timesort: e.timesort || null,
                  courseName: e.course ? (e.course.fullname || '') : '',
                  courseCode: e.course ? (e.course.shortname || '') : '',
                  url: e.url || ''
                }));
              } catch(e) {}

              try {
                const nRes = await callWS('message_popup_get_popup_notifications', {
                  useridto: (window.M && M.cfg && M.cfg.userid) ? M.cfg.userid : 0,
                  limit: 15, offset: 0
                });
                const ns = (nRes && nRes.notifications) ? nRes.notifications : [];
                out.notifications = ns.map(n => ({
                  id: n.id,
                  subject: n.subject || '',
                  text: (n.smallmessage || n.text || '').replace(/<[^>]+>/g, '').slice(0, 220),
                  timecreated: n.timecreated || null,
                  read: !!n.read
                }));
              } catch(e) {}

              return JSON.stringify(out);
            })();
            """#

            webView.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { result in
                if case .success(let value) = result,
                   let jsonStr = value as? String,
                   let data = jsonStr.data(using: .utf8),
                   let payload = try? JSONDecoder().decode(ELearningExtractedPayload.self, from: data) {
                    DispatchQueue.main.async {
                        self.parent.onSynced(payload)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.parent.onStatus("تعذر قراءة بيانات المواد تلقائياً، أعد المحاولة بعد تحميل الصفحة.")
                        self.syncedOnce = false
                    }
                }
            }
        }
    }
}
