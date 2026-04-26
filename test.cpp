
#include <iostream>
using namespace std;

class Base {
public:
    virtual void show() {
        cout << "Base show" << endl;
    }
    void showNonVirtual() {
        cout << "Base showNonVirtual" << endl;
    }
};

class Derived : public Base {
public:
    void show() override {
        cout << "Derived show" << endl;
    }
    void showNonVirtual() {
        cout << "Derived showNonVirtual" << endl;
    }
};

int main() {
    Derived d;
    Base* b = &d;

    // Polymorphism 多态是指通过基类指针或引用调用虚函数时，实际执行哪个函数由对象的真实类型决定，而不是指针类型，这一机制通过 vtable + vptr 在运行时实现。
    d.show();  // 调用Derived::show()
    b->show();  // 调用Derived::show()，因为show是虚函数


    d.showNonVirtual();  // 调用Derived::showNonVirtual()
    b->showNonVirtual();  // 调用Base::showNonVirtual()，因为showNonVirtual不是虚函数
    return 0;
}