SCHEME=SplitBill
DESTINATION='platform=iOS Simulator,name=iPhone 17'

test:
	xcodebuild test -scheme $(SCHEME) -destination $(DESTINATION) 2>&1 | xcsift -w

build:
	xcodebuild build -scheme $(SCHEME) -destination $(DESTINATION) 2>&1 | xcsift -w
