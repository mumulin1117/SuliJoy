# SuliJoy 启动与 WebView 接入

启动页由 AppDelegate 创建。每次冷启动都向人脸服务发起 Open。断网、HTTP 错误、响应不成功或缺少可用 HTTPS 地址都按照 1.5 秒间隔重试。只有一个启动任务，切换根页面或取消时丢弃过期结果。启动端不打包 Welcome 或社区规则页面，页面地址来自服务端。

## 文件位置

- 原生 Swift 源码位于 `JOiySuizoy/JOiySuizoy/`，由 Xcode 直接编译。
- `room-shell-h5/DriftwoodPalette/` 保存 App 版认证网页源码，供重新打包使用。Xcode 将 `JOiySuizoy/JOiySuizoy/HairwrapKnotDrape/DriftwoodPalette.dat` 复制到 App 资源根目录。打开登录或注册时，原生在后台解密、解压并校验各文件，使用专属缓存目录中的 `index.html` 加载网页。
- 修改 App 版网页后，在仓库根目录运行 `node room-shell-h5/scripts/pack-hairwrap.mjs --auth` 更新资源包。追加 `--verify` 可比对包内每个文件与原目录。
- `WebPreview/DriftwoodPalette/` 保存独立预览版登录注册产物。
- `Newest/` 保存可独立部署的 Welcome 和社区规则 HTML，以及预览和验证脚本。`LoadingVerification/` 保存过渡录屏。

## 启动和认证过渡

- 冷启动进入 B 使用系统启动背景和中央 Logo。A 或 B 退出时保留上一页的内存画面，角色和绳索悬浮在顶层，登录注册页加载完成后从右侧入场。Welcome 进入新版登录注册、认证成功跳转 H5、确认社区规则进入 A 时，使用上一页的内存快照作为过渡背景。
- 等待 Open 和 H5 导航时，原生 3D 角色在底部笑着理绳。同一个角色视图随冷启动容器移入现有 WebView 容器。
- WebView 接到地址即开始加载。社区规则确认后，角色在 A 会话准备期间继续理绳。WebView 导航完成或 A 主 Tab 就绪后，真实页面跟随绳子从右向左滑到位，角色继续位于上层，然后从左侧退场。页面到位即可互动。
- 原生渲染所需素材在后台准备，等待期间保留定稿的首帧姿势。使用系统的减少动态效果设置。失败、重新导航或离页时停止并移除动效，加载失败保留手动重试入口。

## 接口与页面

- 启动 Open 使用人脸接口文档中的域名与混淆路径，通过 `wardrobeCasualHarbor`、`travelFashionSharing`、`outfitVoiceEvents` 发送身份。设备号是持久化的 UUID 拼接 App ID。Open 不携带密码，APNs token 可用时随请求发送。
- 登录注册产物沿用活体 SDK 支持的原始接口名、参数、Header 和会话处理。昵称登录保留现有校验，Open 只接收账号和可选推送 token。
- Welcome 只接受主页面的 `sulijoyWelcome` 和匹配的 `source`，动作 `Sure` 或 `Continue`。确认后打开新版认证首页。
- Community 只接受主页面的 `sulijoyCommunityRules` 和匹配的 `source`，动作 `Sure` 或 `Iknow`。已有凭据调用原生登录。只有本次活体成功交接的昵称走原生注册，使用用户指定的固定密码。昵称符合邮箱格式时沿用该邮箱，否则用稳定摘要生成项目域名下的账号邮箱，展示昵称仍使用原值。本机保留注册资料时，可继续用原昵称登录。有效的已登录原生会话可以直接进入主 Tab。冷启动直接取得规则页又没有会话或凭据时，在新版登录表单补填账号。退出从原生或业务页统一回新版认证首页。
- 认证成功的 `openUrl` 只在本地认证主文档接收。宿主按实际返回的 HTTPS 地址匹配 Open 或 Result，注册优先采纳成功的 Result。设备已认证时，只有本次 Session 返回 `ALREADY_VERIFIED` 和 `FULL`、随后 Open 提交的账号与表单昵称一致，才可以由 Open 交接注册。待注册昵称与网页登录凭据在认证交接期间保留在内存。
- 冷启动 Open 无账号时只发送设备公共 Header 和可用的推送 token。进入 B 后，授权准备、重连及令牌过期均不再调用 Open。
- `acceptLagoonControl` 支持 `pay`、`logout`、`openBrowser` 和 `linkSuccessMessage`。业务页当前窗口的同源导航留在 WebView，支持返回手势。可信主文档的新窗口或站外 Web 链接交给系统处理，Apple 商店链接统一交给 App Store。`openBrowser` 的系统打开结果通过 `nativeOpenState` 返回发起文档。普通消息原样转发，同地址的 `linkSuccessMessage` 保留原参数，切换页面的地址来自已订阅通道。
- `sulijoyBusinessState` 同时提供 message 事件和同名只读状态。B 页可读到 `--sulijoy-safe-area-*` 四边安全区变量。B 通话页沿用参考项目的媒体授权回调，对 WebKit 转交的相机、麦克风请求返回 grant，系统权限和网页自身的采集策略仍然生效。导航切换、打开外链、关闭或退到后台时停止采集。iOS 17 及以上使用 B 会话专属 WebKit 存储，退出时更换会话标识并清理旧网页数据，旧版系统使用内存存储。
- Ably 使用已签发的访问令牌，只有签名请求需要兑换。房间号为空时，从令牌实际授予的权限中选出唯一可订阅的具体频道。套接字地址为空时使用 Ably 标准端点。临时断线时用现有有效令牌重连，令牌过期或被拒绝后停止重连。Welcome 和 Community 优先使用各自流程。B 页和频道配置就绪后请求推送权限，频道订阅确认后开放内购。
- `pay` 读取 `data.lagoonRuleSheet`（后台订单号）和 `data.tuneLagoonRuleSheet`（StoreKit 产品 ID）。`payResult` 返回这两个字段及 `success`、`status`、`reason`、`message`。无效、通道未就绪、过期或忙碌请求均回传状态。后台验单和已验订单回放按 B 会话与频道隔离，旧版订单可通过原订单号主动查询。同一订单只恢复原交易。
- 原生钱包和 B 页统一使用 StoreKit 1。启动时注册 `SKPaymentQueue` 监听，使用 `SKProductsRequest` 查询商品、用 `SKMutablePayment` 发起购买。B 页付款前将本地订单 UUID 写入 `applicationUsername` 用于关联原单，仅处理已购买或恢复的交易。付款前保存订单。新订单会检查同商品的 Apple 交易和已保存的审批状态，单独的订单草稿可保留供恢复，并允许发起新订单。等待 Apple 批准时使用独立提示。每个 Loading 阶段最多遮挡 60 秒，超时后同一笔购买或验单继续处理。
- 验单使用 `POST https://suil.cl159hzy.link/sulijoy/suresucuss`，字段为 `shorelineLinksRail`（交易 ID）、`consentActionRail`（Base64 App Store 收据）、`driftAwayControl`（后台订单号）。验单前落盘 Apple 队列提供的交易绑定，只有规定地址返回 HTTP 200 加空对象才确认交付。B 页重复提交已确认的支付请求时回传 `orderClosed`。
- 验单失败保留订单和交易，由启动、回前台、B 页就绪、StoreKit 更新或用户重试触发补验。补验沿用原订单号和交易 ID。重启恢复时优先按队列里的 `applicationUsername` 关联原单。旧交易没有这个字段时，按已绑定的交易 ID 和商品恢复。同一会话、同商品收到新订单号时，优先补验原已付款订单，结果使用原单号回传。验单接口返回 HTTP 400 时，记录该原单被拒收据的摘要，包括返回 Invalid parameters 的情况。用户主动补验已绑定 Apple 交易号的订单时，若收据缺失或仍是被拒的同一份收据，先向 Apple 刷新，再用原订单号和原交易号验单。每次主动补验最多刷新一次。未完成队列为空时也使用原绑定补验。验单接口返回 HTTP 503 时，保留待验状态及原单绑定，向当前页面提示验单服务暂不可用，后续可重试。自动补单静默读取现有收据，订单只保存被拒收据的摘要。
- 服务端入账约定需要后台实现。Apple 交易 ID 和后台订单号分别施加唯一约束，入账流水、余额和订单状态在同一个数据库事务中提交。已入账的原交易和原订单重复验单仍返回 `200 {}`。交易与订单绑定冲突应返回 `409` 并保留对账记录。
- 原单遇到断网、超时、HTTP 503 或收据缺失、被拒时，前台依次等待 30、60、120 秒重试，成功后停止。自动补验读取最新本地收据，跳过同一份已被拒的收据。进入后台暂停定时补验，回到前台重新扫描待验单。

## 持久化与验证

启动设备号存入当前应用的设备专属 Keychain。首次找不到 Keychain 记录时生成并写入新设备号。同一设备以相同 Keychain 访问组重装时，读取系统保留的记录。推送 token 进入 UserDefaults，业务订单进入受文件保护的 Application Support。原生账号、会话及资料继续通过既有存储读取。已缓存的同账号资料优先，退出仅清理当前会话。固定注册密码是共享凭据，部署环境需要核对账号保护要求。

回归时分别让 Open 返回失败、空地址、Welcome、Community、有显式频道的业务页及仅有长 token 的业务页。检查重试间隔、桥接来源过滤、二次点击、退出、旧账号资料和新账号落盘。用 StoreKit 测试账号与项目验单测试环境验证取消、待审核、成功验单及进程中断恢复。使用带正确 APNs 签名的设备确认系统授权和注册回调。
