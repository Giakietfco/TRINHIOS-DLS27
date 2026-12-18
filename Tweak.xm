#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface TRIOverlay : NSObject
@property(nonatomic, strong) UIButton *launcher;
@property(nonatomic, strong) UIView *panel;
@property(nonatomic, strong) UIScrollView *scrollView;
@property(nonatomic, strong) UIView *content;
@property(nonatomic, copy) NSString *activeTab;
@property(nonatomic, copy) NSString *fpsChoice;
@property(nonatomic, assign) BOOL installing;
@end

@implementation TRIOverlay

+ (instancetype)shared {
    static TRIOverlay *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [TRIOverlay new];
        instance.activeTab = @"Home";
        instance.fpsChoice = @"60 FPS";
    });
    return instance;
}

- (UIWindow *)keyWindow {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        UIWindowScene *ws = (UIWindowScene *)scene;
        for (UIWindow *window in ws.windows) {
            if (window.isKeyWindow && !window.hidden) return window;
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return UIApplication.sharedApplication.keyWindow;
#pragma clang diagnostic pop
}

- (void)install {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self install]; });
        return;
    }
    if (self.launcher || self.installing) return;
    UIWindow *window = [self keyWindow];
    if (!window) {
        self.installing = YES;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            self.installing = NO;
            [self install];
        });
        return;
    }

    CGFloat top = window.safeAreaInsets.top;
    self.launcher = [UIButton buttonWithType:UIButtonTypeSystem];
    self.launcher.frame = CGRectMake(14, MAX(90, top + 18), 54, 54);
    self.launcher.layer.cornerRadius = 27;
    self.launcher.backgroundColor = [UIColor colorWithRed:0.34 green:0.20 blue:0.78 alpha:0.96];
    [self.launcher setTitle:@"TRI" forState:UIControlStateNormal];
    [self.launcher setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.launcher.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    self.launcher.layer.borderWidth = 1;
    self.launcher.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor;
    [self.launcher addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragLauncher:)];
    [self.launcher addGestureRecognizer:pan];
    [window addSubview:self.launcher];
}

- (void)dragLauncher:(UIPanGestureRecognizer *)gesture {
    UIView *view = gesture.view;
    UIWindow *window = [self keyWindow];
    if (!view || !window) return;
    CGPoint delta = [gesture translationInView:window];
    CGPoint center = view.center;
    center.x += delta.x;
    center.y += delta.y;
    CGFloat halfW = view.bounds.size.width / 2.0;
    CGFloat halfH = view.bounds.size.height / 2.0;
    UIEdgeInsets safe = window.safeAreaInsets;
    center.x = MIN(MAX(center.x, safe.left + halfW), window.bounds.size.width - safe.right - halfW);
    center.y = MIN(MAX(center.y, safe.top + halfH), window.bounds.size.height - safe.bottom - halfH);
    view.center = center;
    [gesture setTranslation:CGPointZero inView:window];
}

- (void)togglePanel {
    if (self.panel) {
        [self.panel removeFromSuperview];
        self.panel = nil;
        self.scrollView = nil;
        self.content = nil;
        return;
    }
    [self buildPanel];
}

- (UILabel *)label:(NSString *)text size:(CGFloat)size color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.text = text;
    label.textColor = color;
    label.font = [UIFont systemFontOfSize:size weight:UIFontWeightSemibold];
    label.numberOfLines = 0;
    return label;
}

- (UIButton *)button:(NSString *)title action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
    button.layer.cornerRadius = 9;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)buildPanel {
    UIWindow *window = [self keyWindow];
    if (!window) return;

    CGFloat width = MIN(window.bounds.size.width - 24, 370);
    CGFloat height = MIN(window.bounds.size.height - window.safeAreaInsets.top - window.safeAreaInsets.bottom - 28, 500);
    height = MAX(height, 300);
    CGFloat x = (window.bounds.size.width - width) / 2.0;
    CGFloat y = MAX(window.safeAreaInsets.top + 8, (window.bounds.size.height - height) / 2.0);

    self.panel = [[UIView alloc] initWithFrame:CGRectMake(x, y, width, height)];
    self.panel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    self.panel.backgroundColor = [UIColor colorWithRed:0.055 green:0.055 blue:0.085 alpha:0.98];
    self.panel.layer.cornerRadius = 18;
    self.panel.layer.borderWidth = 1;
    self.panel.layer.borderColor = [UIColor colorWithRed:0.48 green:0.34 blue:0.95 alpha:0.8].CGColor;
    self.panel.clipsToBounds = YES;

    UILabel *title = [self label:@"TRINHIOS  •  DLS27" size:17 color:UIColor.whiteColor];
    title.frame = CGRectMake(14, 10, width - 62, 28);
    [self.panel addSubview:title];

    UIButton *close = [self button:@"✕" action:@selector(togglePanel)];
    close.frame = CGRectMake(width - 42, 9, 30, 30);
    [self.panel addSubview:close];

    NSArray *tabs = @[@"Home", @"FPS", @"Camera", @"Privacy"];
    CGFloat tabW = (width - 24) / tabs.count;
    for (NSUInteger i = 0; i < tabs.count; i++) {
        UIButton *tab = [UIButton buttonWithType:UIButtonTypeSystem];
        [tab setTitle:tabs[i] forState:UIControlStateNormal];
        [tab setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        tab.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
        tab.backgroundColor = [tabs[i] isEqualToString:self.activeTab]
            ? [UIColor colorWithRed:0.38 green:0.25 blue:0.85 alpha:1]
            : [UIColor colorWithWhite:1 alpha:0.08];
        tab.layer.cornerRadius = 8;
        tab.frame = CGRectMake(12 + i * tabW, 45, tabW - 5, 32);
        tab.tag = i;
        [tab addTarget:self action:@selector(selectTab:) forControlEvents:UIControlEventTouchUpInside];
        [self.panel addSubview:tab];
    }

    UILabel *note = [self label:@"Prototype UI • Chưa thay đổi game engine" size:10
                           color:[UIColor colorWithWhite:0.72 alpha:1]];
    note.frame = CGRectMake(14, 82, width - 28, 18);
    [self.panel addSubview:note];

    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(12, 105, width - 24, height - 117)];
    self.scrollView.alwaysBounceVertical = YES;
    self.scrollView.showsVerticalScrollIndicator = YES;
    [self.panel addSubview:self.scrollView];

    self.content = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width - 24, 10)];
    [self.scrollView addSubview:self.content];
    [self renderActiveTab];
    [window addSubview:self.panel];
}

- (void)selectTab:(UIButton *)sender {
    NSArray *tabs = @[@"Home", @"FPS", @"Camera", @"Privacy"];
    if (sender.tag < tabs.count) self.activeTab = tabs[sender.tag];
    [self.panel removeFromSuperview];
    self.panel = nil;
    [self buildPanel];
}

- (void)addInfo:(NSString *)title detail:(NSString *)detail y:(CGFloat)y {
    CGFloat width = self.content.bounds.size.width;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, width, 66)];
    card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.07];
    card.layer.cornerRadius = 10;
    UILabel *heading = [self label:title size:13 color:UIColor.whiteColor];
    heading.frame = CGRectMake(12, 7, width - 24, 22);
    UILabel *sub = [self label:detail size:10 color:[UIColor colorWithWhite:0.72 alpha:1]];
    sub.font = [UIFont systemFontOfSize:10];
    sub.frame = CGRectMake(12, 30, width - 24, 30);
    [card addSubview:heading];
    [card addSubview:sub];
    [self.content addSubview:card];
}

- (void)finishContentAt:(CGFloat)height {
    self.content.frame = CGRectMake(0, 0, self.scrollView.bounds.size.width, height);
    self.scrollView.contentSize = CGSizeMake(self.scrollView.bounds.size.width, height);
}

- (void)renderActiveTab {
    for (UIView *view in self.content.subviews) [view removeFromSuperview];

    if ([self.activeTab isEqualToString:@"Home"]) {
        [self addInfo:@"TRINHIOS DLS27" detail:@"Bảng điều khiển giao diện thử nghiệm." y:0];
        [self addInfo:@"Build target" detail:@"DLS 27.030 • iOS 15+ • ARM64" y:76];
        [self addInfo:@"Nguyên tắc" detail:@"Không can thiệp PvP, anti-cheat hoặc dữ liệu game trái phép." y:152];
        [self finishContentAt:226];
    } else if ([self.activeTab isEqualToString:@"FPS"]) {
        [self addInfo:@"FPS preference" detail:[NSString stringWithFormat:@"Lựa chọn hiện tại: %@", self.fpsChoice] y:0];
        NSArray *choices = @[@"30 FPS", @"60 FPS", @"120 FPS"];
        CGFloat w = (self.content.bounds.size.width - 20) / 3;
        for (NSUInteger i = 0; i < choices.count; i++) {
            UIButton *b = [self button:choices[i] action:@selector(selectFPS:)];
            b.frame = CGRectMake(i * (w + 10), 78, w, 42);
            b.tag = i;
            if ([choices[i] isEqualToString:self.fpsChoice])
                b.backgroundColor = [UIColor colorWithRed:0.38 green:0.25 blue:0.85 alpha:1];
            [self.content addSubview:b];
        }
        [self addInfo:@"Trạng thái" detail:@"Chỉ lưu lựa chọn giao diện; chưa áp dụng vào engine." y:134];
        [self addInfo:@"Điều kiện tích hợp" detail:@"Cần API FPS chính thức hoặc mã nguồn được phép tích hợp." y:210];
        [self finishContentAt:284];
    } else if ([self.activeTab isEqualToString:@"Camera"]) {
        [self addInfo:@"Camera settings" detail:@"Khu vực dành cho tùy chọn camera hợp lệ." y:0];
        [self addInfo:@"Tích hợp" detail:@"Chỉ triển khai khi có API camera được hỗ trợ." y:76];
        [self finishContentAt:150];
    } else {
        [self addInfo:@"Integrity checks" detail:@"Dự kiến: kiểm tra cấu hình và tính toàn vẹn cục bộ." y:0];
        [self addInfo:@"Privacy diagnostics" detail:@"Dự kiến: hiển thị quyền ứng dụng và trạng thái quyền riêng tư." y:76];
        [self addInfo:@"Giới hạn" detail:@"Không ẩn tiến trình, né phát hiện hoặc vô hiệu hóa telemetry." y:152];
        [self finishContentAt:226];
    }
}

- (void)selectFPS:(UIButton *)sender {
    NSArray *choices = @[@"30 FPS", @"60 FPS", @"120 FPS"];
    if (sender.tag < choices.count) self.fpsChoice = choices[sender.tag];
    [self renderActiveTab];
}

@end

%ctor {
    @autoreleasepool {
        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(__unused NSNotification *note) {
            [[TRIOverlay shared] install];
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            [[TRIOverlay shared] install];
        });
    }
}
