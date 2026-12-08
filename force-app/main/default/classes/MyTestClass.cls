public with sharing class MyTestClass {
    private String name;

    public MyTestClass(String name) {
        this.name = name;
    }

    public String getGreeting() {
        return 'Hello, ' + name + '!';
    }
}
