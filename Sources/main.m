#import <UIKit/UIKit.h>
#include <dlfcn.h>

#define VERIFY_API_URL @"http://127.0.0.1:8080/api.php"

@interface MainPanelViewController : UIViewController
@property (nonatomic, strong) NSMutableArray<NSValue *> *loadedHandles;
@property (nonatomic, strong) UILabel *statusLogLabel;
@end

@implementation MainPanelViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.09 blue:0.16 alpha:1.0];
    self.loadedHandles = [NSMutableArray array];

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 70, self.view.bounds.size.width - 40, 40)];
    titleLabel.text = @"PANEL ADDICTIVE";
    titleLabel.textColor = [UIColor colorWithRed:0.22 green:0.74 blue:0.97 alpha:1.0];
    titleLabel.font = [UIFont boldSystemFontOfSize:24];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:titleLabel];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(20, 140, self.view.bounds.size.width - 40, 80)];
    card.backgroundColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.23 alpha:1.0];
    card.layer.cornerRadius = 14;
    [self.view addSubview:card];

    UILabel *funcLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, 180, 40)];
    funcLabel.text = @"ficelock";
    funcLabel.textColor = [UIColor whiteColor];
    funcLabel.font = [UIFont boldSystemFontOfSize:19];
    [card addSubview:funcLabel];

    UISwitch *ficelockSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(card.bounds.size.width - 70, 24, 51, 31)];
    ficelockSwitch.onTintColor = [UIColor systemGreenColor];
    [ficelockSwitch addTarget:self action:@selector(toggleFicelock:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:ficelockSwitch];

    self.statusLogLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 240, self.view.bounds.size.width - 40, 240)];
    self.statusLogLabel.textColor = [UIColor lightGrayColor];
    self.statusLogLabel.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightRegular];
    self.statusLogLabel.numberOfLines = 0;
    self.statusLogLabel.text = @"Trạng thái: ficelock đang tắt.";
    [self.view addSubview:self.statusLogLabel];
}

- (void)toggleFicelock:(UISwitch *)sender {
    NSArray *dylibNames = @[
        @"duyphapios.dylib", @"duyphapios1.dylib", @"duyphapios2.dylib",
        @"duyphapios3.dylib", @"duyphapios4.dylib", @"duyphapios5.dylib", @"duyphapios6.dylib"
    ];

    if (sender.isOn) {
        [self.loadedHandles removeAllObjects];
        NSString *frameworksPath = [[NSBundle mainBundle] privateFrameworksPath];
        NSMutableString *log = [NSMutableString stringWithString:@"Đang chạy ficelock:\n"];
        for (NSString *dylib in dylibNames) {
            NSString *fullPath = [frameworksPath stringByAppendingPathComponent:dylib];
            void *handle = dlopen([fullPath UTF8String], RTLD_NOW);
            if (handle != NULL) {
                [self.loadedHandles addObject:[NSValue valueWithPointer:handle]];
                [log appendFormat:@"[OK] %@\n", dylib];
            } else {
                const char *err = dlerror();
                [log appendFormat:@"[LỖI] %@: %s\n", dylib, err ? err : "Không tìm thấy"];
            }
        }
        self.statusLogLabel.text = log;
    } else {
        for (NSValue *val in self.loadedHandles) {
            void *handle = [val pointerValue];
            if (handle) dlclose(handle);
        }
        [self.loadedHandles removeAllObjects];
        self.statusLogLabel.text = @"Trạng thái: Đã tắt ficelock.";
    }
}
@end

@interface KeyLoginViewController : UIViewController
@property (nonatomic, strong) UITextField *keyField;
@property (nonatomic, strong) UILabel *msgLabel;
@property (nonatomic, strong) UIButton *confirmBtn;
@end

@implementation KeyLoginViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.09 blue:0.16 alpha:1.0];

    UILabel *header = [[UILabel alloc] initWithFrame:CGRectMake(20, 100, self.view.bounds.size.width - 40, 40)];
    header.text = @"NHẬP KEY PANEL";
    header.textColor = [UIColor whiteColor];
    header.font = [UIFont boldSystemFontOfSize:22];
    header.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:header];

    self.keyField = [[UITextField alloc] initWithFrame:CGRectMake(30, 170, self.view.bounds.size.width - 60, 50)];
    self.keyField.backgroundColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.23 alpha:1.0];
    self.keyField.textColor = [UIColor whiteColor];
    self.keyField.layer.cornerRadius = 10;
    self.keyField.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.keyField];

    self.confirmBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.confirmBtn.frame = CGRectMake(30, 240, self.view.bounds.size.width - 60, 50);
    self.confirmBtn.backgroundColor = [UIColor colorWithRed:0.01 green:0.52 blue:0.78 alpha:1.0];
    [self.confirmBtn setTitle:@"Xác Nhận Key" forState:UIControlStateNormal];
    [self.confirmBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.confirmBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    self.confirmBtn.layer.cornerRadius = 10;
    [self.confirmBtn addTarget:self action:@selector(verifyKeyAction) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.confirmBtn];

    self.msgLabel = [[UILabel alloc] initWithFrame:CGRectMake(30, 310, self.view.bounds.size.width - 60, 70)];
    self.msgLabel.textColor = [UIColor systemRedColor];
    self.msgLabel.textAlignment = NSTextAlignmentCenter;
    self.msgLabel.numberOfLines = 0;
    [self.view addSubview:self.msgLabel];
}

- (void)verifyKeyAction {
    NSString *key = [self.keyField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (key.length == 0) {
        self.msgLabel.text = @"Vui lòng nhập key!";
        return;
    }
    self.confirmBtn.enabled = NO;
    NSString *deviceId = [[[UIDevice currentDevice] identifierForVendor] UUIDString] ?: @"ios_device";
    NSString *encodedKey = [key stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@?action=verify&key=%@&device=%@", VERIFY_API_URL, encodedKey, deviceId]];

    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.confirmBtn.enabled = YES;
            if (error || !data) {
                self.msgLabel.text = @"Không kết nối được server!";
                return;
            }
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if ([json[@"status"] isEqualToString:@"success"]) {
                MainPanelViewController *panelVC = [[MainPanelViewController alloc] init];
                panelVC.modalPresentationStyle = UIModalPresentationFullScreen;
                [self presentViewController:panelVC animated:YES completion:nil];
            } else {
                self.msgLabel.text = json[@"message"] ?: @"Key không hợp lệ!";
            }
        });
    }] resume];
}
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.rootViewController = [[KeyLoginViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char * argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
