#import <UIKit/UIKit.h>
#import <CoreImage/CoreImage.h>
#import <Photos/Photos.h>

@interface LocketBoothViewController : UIViewController <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic, strong) NSMutableArray<UIImage *> *selectedImages;
@property (nonatomic, strong) UIImageView *previewImageView;
@property (nonatomic, assign) NSInteger layoutMode; // 0 = 2x2 Square, 1 = 4-Cut Strip
@property (nonatomic, assign) NSInteger themeMode;  // 0 = Locket Gold, 1 = Classic White, 2 = Pink Pastel, 3 = Film Black
@property (nonatomic, assign) NSInteger filterMode; // 0 = Original, 1 = Film Warm, 2 = Vintage, 3 = B&W
@property (nonatomic, strong) UILabel *statusLabel;
@end

@implementation LocketBoothViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.07 green:0.07 blue:0.09 alpha:1.0];
    self.selectedImages = [NSMutableArray array];
    self.layoutMode = 0;
    self.themeMode = 0;
    self.filterMode = 0;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, self.view.bounds.size.width - 100, 32)];
    title.text = @"Locket Booth Studio";
    title.textColor = [UIColor colorWithRed:1.0 green:0.72 blue:0.0 alpha:1.0];
    title.font = [UIFont boldSystemFontOfSize:20];
    [self.view addSubview:title];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(self.view.bounds.size.width - 75, 20, 55, 32);
    [closeBtn setTitle:@"Đóng" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:closeBtn];

    CGFloat w = self.view.bounds.size.width;
    self.previewImageView = [[UIImageView alloc] initWithFrame:CGRectMake(24, 66, w - 48, w - 48)];
    self.previewImageView.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
    self.previewImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.previewImageView.layer.cornerRadius = 16;
    self.previewImageView.clipsToBounds = YES;
    [self.view addSubview:self.previewImageView];

    CGFloat y = CGRectGetMaxY(self.previewImageView.frame) + 14;

    // Layout Segment
    UISegmentedControl *layoutSeg = [[UISegmentedControl alloc] initWithItems:@[@"Locket 2x2", @"4-Cut Dọc"]];
    layoutSeg.frame = CGRectMake(24, y, w - 48, 32);
    layoutSeg.selectedSegmentIndex = 0;
    [layoutSeg addTarget:self action:@selector(layoutChanged:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:layoutSeg];
    y += 42;

    // Theme Segment
    UISegmentedControl *themeSeg = [[UISegmentedControl alloc] initWithItems:@[@"Gold", @"Trắng", @"Hồng", @"Film Đen"]];
    themeSeg.frame = CGRectMake(24, y, w - 48, 32);
    themeSeg.selectedSegmentIndex = 0;
    [themeSeg addTarget:self action:@selector(themeChanged:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:themeSeg];
    y += 42;

    // Filter Segment
    UISegmentedControl *filterSeg = [[UISegmentedControl alloc] initWithItems:@[@"Gốc", @"Film Ấm", @"Vintage", @"B&W"]];
    filterSeg.frame = CGRectMake(24, y, w - 48, 32);
    filterSeg.selectedSegmentIndex = 0;
    [filterSeg addTarget:self action:@selector(filterChanged:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:filterSeg];
    y += 46;

    // Action Buttons
    CGFloat btnW = (w - 58) / 2.0;
    UIButton *pickBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pickBtn.frame = CGRectMake(24, y, btnW, 44);
    pickBtn.backgroundColor = [UIColor colorWithWhite:0.2 alpha:1.0];
    pickBtn.layer.cornerRadius = 12;
    [pickBtn setTitle:@"Chọn ảnh (0/4)" forState:UIControlStateNormal];
    [pickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pickBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    pickBtn.tag = 101;
    [pickBtn addTarget:self action:@selector(pickPhotoTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:pickBtn];

    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    saveBtn.frame = CGRectMake(24 + btnW + 10, y, btnW, 44);
    saveBtn.backgroundColor = [UIColor colorWithRed:1.0 green:0.72 blue:0.0 alpha:1.0];
    saveBtn.layer.cornerRadius = 12;
    [saveBtn setTitle:@"Lưu vào Album" forState:UIControlStateNormal];
    [saveBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    saveBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [saveBtn addTarget:self action:@selector(saveImageTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:saveBtn];
    y += 52;

    UIButton *clearBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    clearBtn.frame = CGRectMake(24, y, w - 48, 34);
    [clearBtn setTitle:@"Xóa ảnh đã chọn" forState:UIControlStateNormal];
    [clearBtn setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
    [clearBtn addTarget:self action:@selector(clearTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:clearBtn];
    y += 38;

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(24, y, w - 48, 24)];
    self.statusLabel.text = @"Bấm 'Chọn ảnh' lần lượt tới đủ 4 tấm";
    self.statusLabel.textColor = [UIColor lightGrayColor];
    self.statusLabel.font = [UIFont systemFontOfSize:12];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.statusLabel];

    [self renderCollage];
}

- (void)closeTapped { [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)layoutChanged:(UISegmentedControl *)s { self.layoutMode = s.selectedSegmentIndex; [self renderCollage]; }
- (void)themeChanged:(UISegmentedControl *)s { self.themeMode = s.selectedSegmentIndex; [self renderCollage]; }
- (void)filterChanged:(UISegmentedControl *)s { self.filterMode = s.selectedSegmentIndex; [self renderCollage]; }

- (void)clearTapped {
    [self.selectedImages removeAllObjects];
    UIButton *pickBtn = [self.view viewWithTag:101];
    [pickBtn setTitle:@"Chọn ảnh (0/4)" forState:UIControlStateNormal];
    self.statusLabel.text = @"Đã xóa ảnh.";
    [self renderCollage];
}

- (void)pickPhotoTapped {
    if (self.selectedImages.count >= 4) {
        self.statusLabel.text = @"Đã đủ 4 ảnh! Bấm Lưu hoặc Xóa để chọn lại.";
        return;
    }
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    UIImage *img = info[UIImagePickerControllerOriginalImage];
    if (img && self.selectedImages.count < 4) {
        [self.selectedImages addObject:img];
        UIButton *pickBtn = [self.view viewWithTag:101];
        [pickBtn setTitle:[NSString stringWithFormat:@"Chọn ảnh (%lu/4)", (unsigned long)self.selectedImages.count] forState:UIControlStateNormal];
        self.statusLabel.text = [NSString stringWithFormat:@"Đã thêm tấm %lu/4", (unsigned long)self.selectedImages.count];
        [self renderCollage];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (UIImage *)applyFilterToImage:(UIImage *)input {
    if (self.filterMode == 0 || !input) return input;
    CIImage *ciImg = [[CIImage alloc] initWithImage:input];
    CIFilter *filter = nil;
    if (self.filterMode == 1) {
        filter = [CIFilter filterWithName:@"CIPhotoEffectTransfer"];
    } else if (self.filterMode == 2) {
        filter = [CIFilter filterWithName:@"CIPhotoEffectInstant"];
    } else {
        filter = [CIFilter filterWithName:@"CIPhotoEffectNoir"];
    }
    [filter setValue:ciImg forKey:kCIInputImageKey];
    CIImage *output = filter.outputImage;
    CIContext *ctx = [CIContext contextWithOptions:nil];
    CGImageRef cgImg = [ctx createCGImage:output fromRect:output.extent];
    UIImage *res = [UIImage imageWithCGImage:cgImg scale:input.scale orientation:input.imageOrientation];
    CGImageRelease(cgImg);
    return res;
}

- (void)renderCollage {
    BOOL isGrid = (self.layoutMode == 0);
    CGSize size = isGrid ? CGSizeMake(1200, 1200) : CGSizeMake(800, 2200);

    UIColor *bgColor, *borderColor, *textColor, *slotColor;
    switch (self.themeMode) {
        case 1:
            bgColor = [UIColor whiteColor];
            borderColor = [UIColor colorWithWhite:0.88 alpha:1.0];
            textColor = [UIColor blackColor];
            slotColor = [UIColor colorWithWhite:0.94 alpha:1.0];
            break;
        case 2:
            bgColor = [UIColor colorWithRed:1.0 green:0.84 blue:0.91 alpha:1.0];
            borderColor = [UIColor colorWithRed:1.0 green:0.52 blue:0.7 alpha:1.0];
            textColor = [UIColor colorWithRed:0.48 green:0.11 blue:0.27 alpha:1.0];
            slotColor = [UIColor colorWithRed:1.0 green:0.92 blue:0.95 alpha:1.0];
            break;
        case 3:
            bgColor = [UIColor colorWithWhite:0.05 alpha:1.0];
            borderColor = [UIColor colorWithWhite:0.25 alpha:1.0];
            textColor = [UIColor whiteColor];
            slotColor = [UIColor colorWithWhite:0.12 alpha:1.0];
            break;
        default:
            bgColor = [UIColor colorWithRed:0.08 green:0.08 blue:0.1 alpha:1.0];
            borderColor = [UIColor colorWithRed:1.0 green:0.72 blue:0.0 alpha:1.0];
            textColor = [UIColor colorWithRed:1.0 green:0.72 blue:0.0 alpha:1.0];
            slotColor = [UIColor colorWithWhite:0.15 alpha:1.0];
            break;
    }

    UIGraphicsBeginImageContextWithOptions(size, YES, 1.0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    [bgColor setFill];
    CGContextFillRect(ctx, CGRectMake(0, 0, size.width, size.height));

    [borderColor setStroke];
    CGContextSetLineWidth(ctx, 10);
    CGContextStrokeRect(ctx, CGRectMake(16, 16, size.width - 32, size.height - 32));

    CGFloat pad = isGrid ? 56 : 70;
    CGFloat gap = 28;
    CGFloat footerH = isGrid ? 120 : 160;

    for (int i = 0; i < 4; i++) {
        CGRect slot;
        if (isGrid) {
            CGFloat sw = (size.width - pad * 2 - gap) / 2.0;
            CGFloat sh = (size.height - pad - footerH - gap) / 2.0;
            slot = CGRectMake(pad + (i % 2) * (sw + gap), pad + (i / 2) * (sh + gap), sw, sh);
        } else {
            CGFloat sw = size.width - pad * 2;
            CGFloat sh = (size.height - pad - footerH - gap * 3) / 4.0;
            slot = CGRectMake(pad, pad + i * (sh + gap), sw, sh);
        }

        UIBezierPath *clip = [UIBezierPath bezierPathWithRoundedRect:slot cornerRadius:22];
        [slotColor setFill];
        [clip fill];

        if (i < self.selectedImages.count) {
            CGContextSaveGState(ctx);
            [clip addClip];
            UIImage *img = [self applyFilterToImage:self.selectedImages[i]];
            CGFloat imgRatio = img.size.width / img.size.height;
            CGFloat boxRatio = slot.size.width / slot.size.height;
            CGRect drawRect;
            if (imgRatio > boxRatio) {
                CGFloat dw = slot.size.height * imgRatio;
                drawRect = CGRectMake(slot.origin.x - (dw - slot.size.width) / 2.0, slot.origin.y, dw, slot.size.height);
            } else {
                CGFloat dh = slot.size.width / imgRatio;
                drawRect = CGRectMake(slot.origin.x, slot.origin.y - (dh - slot.size.height) / 2.0, slot.size.width, dh);
            }
            [img drawInRect:drawRect];
            CGContextRestoreGState(ctx);
        }
    }

    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"dd/MM/yyyy";
    NSString *caption = [NSString stringWithFormat:@"LOCKET BOOTH • %@", [df stringFromDate:[NSDate date]]];
    NSDictionary *attrs = @{
        NSFontAttributeName: [UIFont boldSystemFontOfSize:30],
        NSForegroundColorAttributeName: textColor
    };
    CGSize textSize = [caption sizeWithAttributes:attrs];
    [caption drawAtPoint:CGPointMake((size.width - textSize.width) / 2.0, size.height - (footerH * 0.65)) withAttributes:attrs];

    UIImage *finalImg = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    self.previewImageView.image = finalImg;
}

- (void)saveImageTapped {
    if (!self.previewImageView.image) return;
    UIImageWriteToSavedPhotosAlbum(self.previewImageView.image, self, @selector(image:didFinishSavingWithError:contextInfo:), nil);
}

- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error) {
        self.statusLabel.text = @"Lỗi lưu ảnh: hãy cấp quyền Thư viện ảnh cho Locket.";
    } else {
        self.statusLabel.text = @"Đã lưu vào Album! Đóng bảng này và up lên Locket.";
    }
}

@end

// Floating Button Injection
static UIButton *floatingBtn = nil;

@interface LocketBoothLauncher : NSObject
+ (void)openStudio;
@end

@implementation LocketBoothLauncher
+ (void)openStudio {
    UIWindow *keyWin = nil;
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive) {
            for (UIWindow *w in scene.windows) {
                if (w.isKeyWindow) { keyWin = w; break; }
            }
        }
    }
    UIViewController *topVC = keyWin.rootViewController;
    while (topVC.presentedViewController) topVC = topVC.presentedViewController;
    if (topVC) {
        LocketBoothViewController *vc = [[LocketBoothViewController alloc] init];
        [topVC presentViewController:vc animated:YES completion:nil];
    }
}
@end

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    if (!floatingBtn) {
        floatingBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        floatingBtn.frame = CGRectMake(self.bounds.size.width - 78, 115, 62, 34);
        floatingBtn.backgroundColor = [UIColor colorWithRed:1.0 green:0.72 blue:0.0 alpha:0.95];
        floatingBtn.layer.cornerRadius = 17;
        floatingBtn.layer.shadowColor = [UIColor blackColor].CGColor;
        floatingBtn.layer.shadowOpacity = 0.35;
        floatingBtn.layer.shadowRadius = 4;
        [floatingBtn setTitle:@"Booth" forState:UIControlStateNormal];
        [floatingBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        floatingBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
        [floatingBtn addTarget:[LocketBoothLauncher class] action:@selector(openStudio) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:floatingBtn];
    }
    [self bringSubviewToFront:floatingBtn];
}
%end
