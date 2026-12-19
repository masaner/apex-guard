/**
 * @description Unit tests for GuardFlowAction invocable validation in Flows and Agentforce,
 *              covering bulk evaluation, throwOnFailure fault-path propagation, and
 *              non-throwing Decision-routing outputs.
 * @group Tests
 */
@IsTest
private class GuardFlowActionTest {
    @IsTest
    private static void testBulkValidRequestsPass() {
        GuardFlowAction.Request notNullRecordReq = new GuardFlowAction.Request();
        notNullRecordReq.rule = 'IS_NOT_NULL';
        notNullRecordReq.paramName = 'accountRecord';
        notNullRecordReq.recordValue = new Account(Name = 'Acme');

        GuardFlowAction.Request notNullStringReq = new GuardFlowAction.Request();
        notNullStringReq.rule = 'IS_NOT_NULL';
        notNullStringReq.paramName = 'stringField';
        notNullStringReq.stringValue = '';

        GuardFlowAction.Request notNullNumericReq = new GuardFlowAction.Request();
        notNullNumericReq.rule = 'IS_NOT_NULL';
        notNullNumericReq.paramName = 'numericField';
        notNullNumericReq.numericValue = 0;

        GuardFlowAction.Request notNullBooleanReq = new GuardFlowAction.Request();
        notNullBooleanReq.rule = 'IS_NOT_NULL';
        notNullBooleanReq.paramName = 'booleanField';
        notNullBooleanReq.booleanValue = true;

        GuardFlowAction.Request notBlankReq = new GuardFlowAction.Request();
        notBlankReq.rule = 'IS_NOT_BLANK';
        notBlankReq.paramName = 'subject';
        notBlankReq.stringValue = 'Follow up';

        GuardFlowAction.Request rangeReq = new GuardFlowAction.Request();
        rangeReq.rule = 'IS_IN_RANGE';
        rangeReq.paramName = 'discount';
        rangeReq.numericValue = 15;
        rangeReq.minValue = 0;
        rangeReq.maxValue = 50;

        GuardFlowAction.Request idTypeReq = new GuardFlowAction.Request();
        idTypeReq.rule = 'IS_ID_OF_TYPE';
        idTypeReq.paramName = 'accountId';
        idTypeReq.stringValue = '001000000000001AAA';
        idTypeReq.comparisonValue = 'Account';

        GuardFlowAction.Request sobjReq = new GuardFlowAction.Request();
        sobjReq.rule = 'IS_SOBJECT_TYPE';
        sobjReq.paramName = 'record';
        sobjReq.recordValue = new Account(Name = 'Acme');
        sobjReq.comparisonValue = 'Account';

        GuardFlowAction.Request regexReq = new GuardFlowAction.Request();
        regexReq.rule = 'MATCHES_REGEX';
        regexReq.paramName = 'postalCode';
        regexReq.stringValue = '94105';
        regexReq.comparisonValue = '^\\d{5}$';

        List<GuardFlowAction.Result> results = GuardFlowAction.validate(
            new List<GuardFlowAction.Request>{
                notNullRecordReq,
                notNullStringReq,
                notNullNumericReq,
                notNullBooleanReq,
                notBlankReq,
                rangeReq,
                idTypeReq,
                sobjReq,
                regexReq
            }
        );

        Assert.areEqual(9, results.size());
        for (GuardFlowAction.Result res : results) {
            Assert.isTrue(res.isValid, 'Expected valid result for ' + res.paramName);
            Assert.isNull(res.errorMessage);
            Assert.isNull(res.errorCode);
        }
    }

    @IsTest
    private static void testThrowOnFailureDefaultsToTrueForFlowFaultPaths() {
        GuardFlowAction.Request failingReq = new GuardFlowAction.Request();
        failingReq.rule = 'IS_GREATER_THAN';
        failingReq.paramName = 'opportunityAmount';
        failingReq.numericValue = -10;
        failingReq.minValue = 0;
        // throwOnFailure intentionally omitted (null -> defaults to true)

        try {
            GuardFlowAction.validate(new List<GuardFlowAction.Request>{ failingReq });
            Assert.fail('Expected GuardException when throwOnFailure defaults to true.');
        } catch (GuardException ex) {
            Assert.areEqual(GuardException.ERR_GREATER_THAN, ex.getErrorCode());
            Assert.areEqual('opportunityAmount', ex.getParamName());
        }
    }

    @IsTest
    private static void testNonThrowingDecisionModeReturnsStructuredOutputs() {
        GuardFlowAction.Request validReq = new GuardFlowAction.Request();
        validReq.rule = 'IS_VALID_ID';
        validReq.paramName = 'contactId';
        validReq.stringValue = '003000000000001AAA';
        validReq.throwOnFailure = false;

        GuardFlowAction.Request invalidBlank = new GuardFlowAction.Request();
        invalidBlank.rule = 'IS_NOT_BLANK';
        invalidBlank.paramName = 'caseSubject';
        invalidBlank.stringValue = '   ';
        invalidBlank.throwOnFailure = false;

        GuardFlowAction.Request invalidLength = new GuardFlowAction.Request();
        invalidLength.rule = 'HAS_MAX_LENGTH';
        invalidLength.paramName = 'code';
        invalidLength.stringValue = 'TOOLONG';
        invalidLength.integerValue = 3;
        invalidLength.throwOnFailure = false;

        GuardFlowAction.Request invalidZero = new GuardFlowAction.Request();
        invalidZero.rule = 'IS_NOT_ZERO';
        invalidZero.paramName = 'quantity';
        invalidZero.numericValue = 0;
        invalidZero.customMessage = 'Quantity cannot be zero in Flow.';
        invalidZero.throwOnFailure = false;

        GuardFlowAction.Request unknownRule = new GuardFlowAction.Request();
        unknownRule.rule = 'NON_EXISTENT_RULE';
        unknownRule.paramName = 'badRule';
        unknownRule.throwOnFailure = false;

        GuardFlowAction.Request badIntComparison = new GuardFlowAction.Request();
        badIntComparison.rule = 'HAS_MAX_LENGTH';
        badIntComparison.paramName = 'badIntComparison';
        badIntComparison.stringValue = 'ABC';
        badIntComparison.comparisonValue = 'abc';
        badIntComparison.throwOnFailure = false;

        GuardFlowAction.Request noIntBound = new GuardFlowAction.Request();
        noIntBound.rule = 'HAS_LENGTH_EQUAL_TO';
        noIntBound.paramName = 'noIntBound';
        noIntBound.stringValue = 'ABC';
        noIntBound.throwOnFailure = false;

        GuardFlowAction.Request badDecComparison = new GuardFlowAction.Request();
        badDecComparison.rule = 'IS_GREATER_THAN';
        badDecComparison.paramName = 'badDecComparison';
        badDecComparison.numericValue = 5;
        badDecComparison.comparisonValue = 'abc';
        badDecComparison.throwOnFailure = false;

        GuardFlowAction.Request noDecBound = new GuardFlowAction.Request();
        noDecBound.rule = 'IS_LESS_THAN';
        noDecBound.paramName = 'noDecBound';
        noDecBound.numericValue = 5;
        noDecBound.throwOnFailure = false;

        GuardFlowAction.Request blankType = new GuardFlowAction.Request();
        blankType.rule = 'IS_SOBJECT_TYPE';
        blankType.paramName = 'blankType';
        blankType.recordValue = new Account(Name = 'Acme');
        blankType.throwOnFailure = false;

        GuardFlowAction.Request unknownType = new GuardFlowAction.Request();
        unknownType.rule = 'IS_SOBJECT_TYPE';
        unknownType.paramName = 'unknownType';
        unknownType.recordValue = new Account(Name = 'Acme');
        unknownType.comparisonValue = 'NotARealObject__c';
        unknownType.throwOnFailure = false;

        List<GuardFlowAction.Result> results = GuardFlowAction.validate(
            new List<GuardFlowAction.Request>{
                validReq,
                invalidBlank,
                invalidLength,
                invalidZero,
                unknownRule,
                badIntComparison,
                noIntBound,
                badDecComparison,
                noDecBound,
                blankType,
                unknownType
            }
        );

        Assert.areEqual(11, results.size());

        Assert.isTrue(results[0].isValid);

        Assert.isFalse(results[1].isValid);
        Assert.areEqual(GuardException.ERR_BLANK_STRING, results[1].errorCode);
        Assert.areEqual('caseSubject', results[1].paramName);
        Assert.isTrue(results[1].errorMessage.contains('caseSubject'));

        Assert.isFalse(results[2].isValid);
        Assert.areEqual(GuardException.ERR_MAX_LENGTH, results[2].errorCode);

        Assert.isFalse(results[3].isValid);
        Assert.areEqual(GuardException.ERR_ZERO_VALUE, results[3].errorCode);
        Assert.areEqual('Quantity cannot be zero in Flow.', results[3].errorMessage);

        Assert.isFalse(results[4].isValid);
        Assert.areEqual(GuardException.ERR_INVALID_GUARD_ARGUMENT, results[4].errorCode);

        for (Integer i = 5; i < 11; i++) {
            Assert.isFalse(results[i].isValid, 'Expected failure at index ' + i);
            Assert.areEqual(GuardException.ERR_INVALID_GUARD_ARGUMENT, results[i].errorCode);
        }
    }

    @IsTest
    private static void testEmptyAndNullRequestLists() {
        Assert.areEqual(0, GuardFlowAction.validate(null).size());
        Assert.areEqual(0, GuardFlowAction.validate(new List<GuardFlowAction.Request>()).size());
        try {
            GuardFlowAction.validate(new List<GuardFlowAction.Request>{ null });
            Assert.fail('Expected GuardException for a null request element.');
        } catch (GuardException ex) {
            Assert.areEqual(GuardException.ERR_NULL_VALUE, ex.getErrorCode());
        }
    }

    @IsTest
    private static void testRemainingFlowRules() {
        List<GuardFlowAction.Request> reqs = new List<GuardFlowAction.Request>();

        GuardFlowAction.Request nullReq = new GuardFlowAction.Request();
        nullReq.rule = 'IS_NULL';
        nullReq.paramName = 'clearedField';
        reqs.add(nullReq);

        GuardFlowAction.Request trueReq = new GuardFlowAction.Request();
        trueReq.rule = 'IS_TRUE';
        trueReq.paramName = 'isActive';
        trueReq.booleanValue = true;
        reqs.add(trueReq);

        GuardFlowAction.Request falseReq = new GuardFlowAction.Request();
        falseReq.rule = 'IS_FALSE';
        falseReq.paramName = 'isBlocked';
        falseReq.booleanValue = false;
        reqs.add(falseReq);

        GuardFlowAction.Request trueCustomMsgReq = new GuardFlowAction.Request();
        trueCustomMsgReq.rule = 'IS_TRUE';
        trueCustomMsgReq.paramName = 'isActive';
        trueCustomMsgReq.booleanValue = true;
        trueCustomMsgReq.customMessage = 'Custom message';
        reqs.add(trueCustomMsgReq);

        GuardFlowAction.Request falseCustomMsgReq = new GuardFlowAction.Request();
        falseCustomMsgReq.rule = 'IS_FALSE';
        falseCustomMsgReq.paramName = 'isBlocked';
        falseCustomMsgReq.booleanValue = false;
        falseCustomMsgReq.customMessage = 'Custom message';
        reqs.add(falseCustomMsgReq);

        GuardFlowAction.Request trueNoParamNameReq = new GuardFlowAction.Request();
        trueNoParamNameReq.rule = 'IS_TRUE';
        trueNoParamNameReq.booleanValue = true;
        reqs.add(trueNoParamNameReq);

        GuardFlowAction.Request falseNoParamNameReq = new GuardFlowAction.Request();
        falseNoParamNameReq.rule = 'IS_FALSE';
        falseNoParamNameReq.booleanValue = false;
        reqs.add(falseNoParamNameReq);

        GuardFlowAction.Request notEmptyReq = new GuardFlowAction.Request();
        notEmptyReq.rule = 'IS_NOT_EMPTY';
        notEmptyReq.paramName = 'text';
        notEmptyReq.stringValue = ' ';
        reqs.add(notEmptyReq);

        GuardFlowAction.Request exactLenReq = new GuardFlowAction.Request();
        exactLenReq.rule = 'HAS_LENGTH_EQUAL_TO';
        exactLenReq.paramName = 'currencyCode';
        exactLenReq.stringValue = 'EUR';
        exactLenReq.integerValue = 3;
        reqs.add(exactLenReq);

        GuardFlowAction.Request exactLenMinValueReq = new GuardFlowAction.Request();
        exactLenMinValueReq.rule = 'HAS_LENGTH_EQUAL_TO';
        exactLenMinValueReq.paramName = 'currencyCode';
        exactLenMinValueReq.stringValue = 'EUR';
        exactLenMinValueReq.minValue = 3;
        reqs.add(exactLenMinValueReq);

        GuardFlowAction.Request exactLenComparisonReq = new GuardFlowAction.Request();
        exactLenComparisonReq.rule = 'HAS_LENGTH_EQUAL_TO';
        exactLenComparisonReq.paramName = 'currencyCode';
        exactLenComparisonReq.stringValue = 'EUR';
        exactLenComparisonReq.comparisonValue = '3';
        reqs.add(exactLenComparisonReq);

        GuardFlowAction.Request gteReq = new GuardFlowAction.Request();
        gteReq.rule = 'IS_GREATER_THAN_OR_EQUAL_TO';
        gteReq.paramName = 'minOrder';
        gteReq.numericValue = 10;
        gteReq.comparisonValue = '10';
        reqs.add(gteReq);

        GuardFlowAction.Request gtReq = new GuardFlowAction.Request();
        gtReq.rule = 'IS_GREATER_THAN';
        gtReq.paramName = 'minOrder';
        gtReq.integerValue = 10;
        gtReq.numericValue = 11;
        reqs.add(gtReq);

        GuardFlowAction.Request ltReq = new GuardFlowAction.Request();
        ltReq.rule = 'IS_LESS_THAN';
        ltReq.paramName = 'retries';
        ltReq.numericValue = 2;
        ltReq.maxValue = 3;
        reqs.add(ltReq);

        GuardFlowAction.Request lteReq = new GuardFlowAction.Request();
        lteReq.rule = 'IS_LESS_THAN_OR_EQUAL_TO';
        lteReq.paramName = 'discount';
        lteReq.numericValue = 25;
        lteReq.maxValue = 25;
        reqs.add(lteReq);

        List<GuardFlowAction.Result> results = GuardFlowAction.validate(reqs);
        Assert.areEqual(15, results.size());
        for (GuardFlowAction.Result res : results) {
            Assert.isTrue(res.isValid, 'Expected valid for ' + res.paramName);
        }
    }

    @IsTest
    private static void testAuraHandledExceptionPaths() {
        Guard.resetContext();
        try {
            GuardContext.setLwcMode(true); // switches failures to AuraHandledException

            GuardFlowAction.Request throwingReq = new GuardFlowAction.Request();
            throwingReq.rule = 'IS_GREATER_THAN';
            throwingReq.paramName = 'opportunityAmount';
            throwingReq.numericValue = -10;
            throwingReq.minValue = 0;
            try {
                GuardFlowAction.validate(new List<GuardFlowAction.Request>{ throwingReq });
                Assert.fail('Expected AuraHandledException when throwOnFailure defaults to true.');
            } catch (AuraHandledException ex) {
                Assert.isTrue(ex.getMessage().contains('opportunityAmount'));
                Assert.areNotEqual('Script-thrown exception', ex.getMessage());
            }

            GuardFlowAction.Request nonThrowingReq = new GuardFlowAction.Request();
            nonThrowingReq.rule = 'IS_NOT_BLANK';
            nonThrowingReq.paramName = 'caseSubject';
            nonThrowingReq.stringValue = '   ';
            nonThrowingReq.throwOnFailure = false;
            List<GuardFlowAction.Result> results = GuardFlowAction.validate(
                new List<GuardFlowAction.Request>{ nonThrowingReq }
            );
            Assert.areEqual(1, results.size());
            Assert.isFalse(results[0].isValid);
            Assert.areEqual('AURA_HANDLED_EXCEPTION', results[0].errorCode);
            Assert.areEqual('caseSubject', results[0].paramName);
            Assert.isTrue(results[0].errorMessage.contains('caseSubject'));
        } finally {
            Guard.resetContext();
        }
    }
}
