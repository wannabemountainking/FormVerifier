//
//  MainView.swift
//  FormVerifier
//
//  Created by YoonieMac on 3/29/26.
//

import SwiftUI
import Combine
import Observation

// MARK: - ViewModel
@Observable
final class FormVerifierViewModel {
    
    // MARK: - Properties
    var cancellable: Set<AnyCancellable> = .init()
    @ObservationIgnored @Published var textFieldName: String = ""
    @ObservationIgnored @Published var textFieldEmail: String = ""
    @ObservationIgnored @Published var textFieldAge: String = ""
    var isNameValid: Bool = false
    var isEmailValid: Bool = false
    var isAgeValid: Bool = false
    
    var showButton: Bool = false
    
    // MARK: - initialization
    init() {
        addNameSubscription()
        addEmailSubscription()
        addAgeSubscription()
    }
    
    // MARK: - Functions
    
    func addNameSubscription() {
        $textFieldName
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .receive(on: DispatchQueue.main)
            .map { name in
                return name.count >= 2
            }
            .sink { [weak self] isValid in
                guard let self else {return}
                self.isNameValid = isValid
            }
            .store(in: &cancellable)
    }
    
    func addEmailSubscription() {
        $textFieldEmail
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .receive(on: DispatchQueue.main)
            .map { email in
                return email.contains("@")
            }
            .sink { [weak self] isValid in
                guard let self else {return}
                self.isEmailValid = isValid
            }
            .store(in: &cancellable)
    }
    
    func addAgeSubscription() {
        $textFieldAge
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .map { age in
                guard let ageInt = Int(age) else { return false }
                return (ageInt > 0 && ageInt <= 120)
            }
            .sink { [weak self] isValid in
                guard let self else {return}
                self.isAgeValid = isValid
            }
            .store(in: &cancellable)
    }
}


// MARK: - UI
struct MainView: View {
    // MARK: - Properties
    @State private var vm: FormVerifierViewModel = .init()
    
    // MARK: - UI
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                
                // MARK: - Name
                inputSection(
                    header: "이름",
                    text: $vm.textFieldName,
                    isFormValid: vm.isNameValid,
                    footer: "* 2글자 이상"
                )
                
                // MARK: - Email
                inputSection(
                    header: "이메일",
                    text: $vm.textFieldEmail,
                    isFormValid: vm.isEmailValid,
                    footer: "* @ 포함"
                )
                
                // MARK: - Age
                inputSection(
                    header: "나이",
                    text: $vm.textFieldAge,
                    isFormValid: vm.isAgeValid,
                    footer: "* 숫자만, 1 ~ 120 자 사이"
                )
                
                
                Button {
                    //action
                    
                } label: {
                    Text("가입하기")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .frame(height: 40)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.borderedProminent)
                .disabled(!vm.isNameValid || !vm.isEmailValid || !vm.isAgeValid)
                
                Text("(세 개 다 유효할 때만 활성화)")

                
                Spacer()
                
            } //:VSTACK
            .navigationTitle("회원 가입")
            .navigationBarTitleDisplayMode(.large)
            .padding(.horizontal, 20)
        } //:NAVIGATION
    }//:body
    
    func inputSection(header: String, text: Binding<String>, isFormValid: Bool, footer: String) -> some View {
        Section {
            TextField("\(header) 입력", text: text)
                .textFieldStyle(.roundedBorder)
                .overlay(alignment: .trailing) {
                    ZStack(alignment: .trailing) {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.green)
                            .opacity(text.wrappedValue.isEmpty ? 0 : isFormValid ? 1 : 0)
                        Image(systemName: "xmark")
                            .foregroundStyle(.red)
                            .opacity(text.wrappedValue.isEmpty ? 0 : isFormValid ? 0 : 1)
                    }
                    .font(.title)
                }
        } header: {
            Text(header)
                .font(.title)
                .fontWeight(.ultraLight)
        } footer: {
            Text(footer)
                .font(.footnote)
                .fontWeight(.semibold)
        }
    }
    
}

#Preview {
    MainView()
}
